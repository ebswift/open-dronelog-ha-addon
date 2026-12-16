// Home Assistant ingress serves this app through the HA origin at
//   http://<ha>:8123/api/hassio_ingress/<token>/
// while the direct port mapping serves it at
//   http://<ha>:8080/
// The Dockerfile rewrites the built SPA to document-relative asset and API URLs
// (index.html refs, the "/api" API base, the maplibre worker + marker icon), so
// the only thing left to pin is the folder the entry document was served from.
// This runs as a classic <script> in <head>, before the module bundle and the
// stylesheet are parsed, so their relative URLs already resolve against <base>.
//
// Both entry shapes are handled: ".../<token>/" -> unchanged, ".../<token>"
// (no trailing slash) -> treated as the app root. At "/" this is a no-op.
(function () {
  "use strict";
  try {
    var p = window.location.pathname || "/";
    var dir = p.charAt(p.length - 1) === "/" ? p : p + "/";
    var base = document.createElement("base");
    base.setAttribute("href", dir);
    document.head.insertBefore(base, document.head.firstChild);
  } catch (err) {
    // Never block the app: fall back to normal relative resolution.
  }
})();
