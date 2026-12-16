# Open DroneLog

Open DroneLog is a local-first drone flight log viewer with interactive charts, 3D maps, and analytics.

## Features

- Import and view DJI and Litchi flight logs
- Interactive telemetry charts (altitude, speed, battery, attitude, RC, GPS, cell voltages)
- 3D flight path maps with terrain, replay, and color-by modes
- Overview analytics with heatmap, donut charts, and maintenance tracking
- Smart auto-tagging with offline reverse geocoding
- Full database backup and restore
- Metric and imperial unit support

## How it works

This add-on runs the Open DroneLog web application inside Home Assistant.
Your data is stored locally on your HA instance — nothing is sent to the cloud.

The app runs behind ingress, so it opens **inside the Home Assistant interface**
from a real sidebar entry: turn on **Show in sidebar** on this app's page
(the entry is offered to non-admin users too, icon `mdi:drone`). Ingress is
proxied by Home Assistant on its own origin under `/api/hassio_ingress/…`; the
image rewrites the SPA's asset and API URLs to be document-relative so the app
works both there and at the direct address.

The direct LAN address still works and is the better choice for bulk uploads or
a full database restore: port **8080** (configurable), or the **Open web UI**
button on the app page.

## Auto-sync

Drop your DJI log files into `/share/drone-logs/` (or any path under `/share` or `/media`) and configure `SYNC_LOGS_PATH` to auto-import them on startup.

## AI chat with private providers

The built-in AI chat refuses OpenAI-compatible provider endpoints on private
network ranges (e.g. `http://192.168.x.x:11434/v1`) unless **Allow private
providers** (`ALLOW_PRIVATE_PROVIDERS`) is enabled in the add-on Configuration.
This only lifts the private-range block; cloud metadata, link-local, multicast
and unspecified addresses stay blocked. Enable it only on a trusted network —
it lets authorized profile users point the app at LAN hosts.
