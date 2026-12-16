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

# --- Home Assistant ingress (native sidebar entry) ---------------------------
# With `ingress: true` (config.yaml) the app is served through the HA origin at
# /api/hassio_ingress/<token>/, but this prebuilt SPA assumes it owns the origin
# root: index.html references /assets/* and the bundle hardcodes the API base
# "/api". Under ingress both resolve against the HA origin root and 404, which
# shows up as a blank page in the sidebar frame.
#
# Rewrite the built files to document-relative URLs and pin <base> to the folder
# index.html was served from, so one image works at "/" (http://<host>:8080/)
# and under the ingress prefix. Each step greps its own result, so an upstream
# layout change fails the build loudly instead of shipping an app that 404s
# inside Home Assistant.
COPY base-href.js /usr/share/nginx/html/base-href.js
RUN set -eu; \
    cd /usr/share/nginx/html; \
    sed -i -E 's#(href|src)="/(assets|favicon|manifest|apple-touch-icon|uuid-polyfill)#\1="\2#g' index.html; \
    sed -i 's#<script src="uuid-polyfill.js"></script>#<script src="base-href.js"></script>\n    <script src="uuid-polyfill.js"></script>#' index.html; \
    grep -q 'src="base-href.js"' index.html; \
    grep -q 'src="assets/' index.html; \
    grep -q 'href="assets/' index.html; \
    # NOTE: single $ — a shell-form RUN is handed to /bin/sh verbatim, so "$$f"
    # would reach the shell as "$$" (its own PID) plus an "f".
    # Also rewrite Vite's __vitePreload assetsURL helper ("/"+dep -> dep) so
    # lazy-loaded chunks (e.g. ChatPanel CSS) resolve against <base> under ingress.
    for f in assets/*.js; do \
        sed -i -E \
            's#"/assets/([^"]*)",import\.meta\.url#"./\1",import.meta.url#g; s#="/api"#="api"#g; s#"/assets/#"assets/#g; s#"modulepreload",([A-Za-z0-9_$]+)=function\(([A-Za-z0-9_$]+)\)\{return"/"\+\2\}#"modulepreload",\1=function(\2){return \2}#g' \
            "$f"; \
    done; \
    grep -rq '="api"' assets/; \
    grep -rqE '"modulepreload",[A-Za-z0-9_$]+=function\(([A-Za-z0-9_$]+)\)\{return \1\}' assets/; \
    ! grep -rq '="/api"' assets/; \
    ! grep -rq '"/assets/' assets/; \
    ! grep -rq 'new URL("/assets/' assets/; \
    ! grep -rqE '"modulepreload",[A-Za-z0-9_$]+=function\(([A-Za-z0-9_$]+)\)\{return"/"\+\1\}' assets/

COPY run.sh /app/run.sh
RUN chmod +x /app/run.sh

ENTRYPOINT ["/app/run.sh"]
