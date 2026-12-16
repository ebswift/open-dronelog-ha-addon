#!/usr/bin/env bash
set -e

# Store persistent data outside /data/drone-logbook because the upstream image
# declares VOLUME ["/data/drone-logbook"], which Docker shadows with an
# anonymous volume on top of HA Supervisor's persistent /data bind mount.
export DATA_DIR="/data/open-dronelog"
mkdir -p "$DATA_DIR"

# Always print banner first so we can see in logs whether the wrapper ran
printf '=============================================\n'
printf ' Open DroneLog — Home Assistant App (ebswift fork)\n'
printf ' DATA_DIR:           %s\n' "$DATA_DIR"

CONFIG_PATH="/data/options.json"

if [ -f "$CONFIG_PATH" ]; then
    DJI_API_KEY=$(jq -r '.DJI_API_KEY // empty' "$CONFIG_PATH")
    if [ -n "$DJI_API_KEY" ]; then
        export DJI_API_KEY
    fi

    KEEP_UPLOADED_FILES=$(jq -r '.KEEP_UPLOADED_FILES // "true"' "$CONFIG_PATH")
    export KEEP_UPLOADED_FILES

    SYNC_LOGS_PATH=$(jq -r '.SYNC_LOGS_PATH // empty' "$CONFIG_PATH")
    if [ -n "$SYNC_LOGS_PATH" ]; then
        export SYNC_LOGS_PATH
        # Create the path if it doesn't exist (harmless if already there)
        mkdir -p "$SYNC_LOGS_PATH" 2>/dev/null || true
    fi

    SYNC_INTERVAL=$(jq -r '.SYNC_INTERVAL // empty' "$CONFIG_PATH")
    if [ -n "$SYNC_INTERVAL" ]; then
        export SYNC_INTERVAL
    fi

    LOG_LEVEL=$(jq -r '.LOG_LEVEL // "info"' "$CONFIG_PATH")
    export RUST_LOG="$LOG_LEVEL"

    # Open DroneLog blocks private-range provider addresses in its chat guard
    # unless CHAT_ALLOW_PRIVATE_PROVIDERS=true is set in the container env.
    # Supervisor exposes no env-var UI for add-ons, so map the bool option.
    ALLOW_PRIVATE_PROVIDERS=$(jq -r '.ALLOW_PRIVATE_PROVIDERS // false' "$CONFIG_PATH")
    if [ "$ALLOW_PRIVATE_PROVIDERS" = "true" ]; then
        export CHAT_ALLOW_PRIVATE_PROVIDERS=true
    fi
else
    printf ' WARNING: /data/options.json not found - using defaults\n'
fi

if [ -n "${DJI_API_KEY:-}" ]; then
    printf ' DJI_API_KEY:        (configured)\n'
else
    printf ' DJI_API_KEY:        (default)\n'
fi
printf ' KEEP_UPLOADED_FILES:%s\n' " ${KEEP_UPLOADED_FILES:-true}"
printf ' SYNC_LOGS_PATH:     %s\n' "${SYNC_LOGS_PATH:-(not set)}"
printf ' SYNC_INTERVAL:      %s\n' "${SYNC_INTERVAL:-(not set)}"
printf ' RUST_LOG:           %s\n' "${RUST_LOG:-info}"
printf ' PRIVATE_PROVIDERS:  %s -> CHAT_ALLOW_PRIVATE_PROVIDERS=%s\n' "${ALLOW_PRIVATE_PROVIDERS:-false}" "${CHAT_ALLOW_PRIVATE_PROVIDERS:-(unset)}"

printf ' /data mounts:\n'
grep ' /data' /proc/mounts 2>/dev/null | sed 's/^/   /' || true
printf ' /data contents:\n'
ls -la /data 2>/dev/null | sed 's/^/   /' || true
printf ' %s contents:\n' "$DATA_DIR"
ls -la "$DATA_DIR" 2>/dev/null | sed 's/^/   /' || true

# Show what files the container sees in the sync path
if [ -n "${SYNC_LOGS_PATH:-}" ] && [ -d "$SYNC_LOGS_PATH" ]; then
    printf ' Files visible in sync path (first 10):\n'
    ls -1 "$SYNC_LOGS_PATH" 2>/dev/null | head -10 | sed 's/^/   /' || true
else
    printf ' SYNC_LOGS_PATH dir does not exist or is not set\n'
fi

printf '=============================================\n'

# Hand off to the real app
exec /app/entrypoint.sh
