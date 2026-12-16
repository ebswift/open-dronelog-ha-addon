FROM ghcr.io/arpanghosh8453/open-dronelog:4.0.0

# Pinned to stable 4.0.0 upstream image.
# Bump version in config.yaml to force Supervisor to rebuild with fresh image.

RUN apt-get update && \
    apt-get install -y --no-install-recommends jq && \
    rm -rf /var/lib/apt/lists/*

# Upstream declares VOLUME ["/data/drone-logbook"], which causes Docker to
# mount an ephemeral anonymous volume at /data/drone-logbook on top of HA
# Supervisor's persistent /data bind mount — wiping databases on every
# container recreate. Store data in a sibling dir under /data instead.
ENV DATA_DIR=/data/open-dronelog

COPY uuid-polyfill.js /usr/share/nginx/html/uuid-polyfill.js
RUN sed -i 's|<script type="module"|<script src="/uuid-polyfill.js"></script>\n    <script type="module"|' /usr/share/nginx/html/index.html && \
    grep -q '/uuid-polyfill.js' /usr/share/nginx/html/index.html

COPY run.sh /app/run.sh
RUN chmod +x /app/run.sh

ENTRYPOINT ["/app/run.sh"]
