#!/usr/bin/env bash
# apertureshift.com — box-side deploy step. Runs ON the AWS box as wbic16.
#
# Verifies the staged site against its sha256 manifest, then (re)builds the
# rootless podman nginx container (quadlet + systemd --user) and curls the
# loopback endpoint until the new hub answers. Never touches host nginx,
# the old docroot, or any other tenant.
set -euo pipefail

STAGE="${HOME}/apertureshift-deploy"
SITE="${STAGE}/site"
PORT=3002
IMAGE="docker.io/library/nginx:alpine"

fail() { echo "DEPLOY-REMOTE: $*" >&2; exit 1; }

# --- verify staged bytes -----------------------------------------------------
[ -d "${SITE}" ] || fail "no staged site at ${SITE}"
[ -f "${STAGE}/manifest.sha256" ] || fail "no manifest at ${STAGE}/manifest.sha256"
( cd "${STAGE}" && sha256sum -c manifest.sha256 --quiet ) || fail "manifest verification FAILED"
echo "manifest: all staged files match their sha256"

# rootless container uid mapping: the nginx worker runs as a mapped uid that is
# neither owner nor group, so staged files must be world-readable.
chmod -R a+rX "${SITE}"

# --- preflight: podman ---------------------------------------------------------
if ! command -v podman >/dev/null 2>&1; then
  cat >&2 <<'MSG'
DEPLOY-REMOTE: podman is not installed on this box. Everything else is
staged and verified. One sudo step installs it (Will):

  sudo apt-get update && sudo apt-get install -y podman uidmap

Then re-run:  bash ~/apertureshift-deploy/deploy-remote.sh
MSG
  exit 42
fi
echo "podman: $(podman --version)"
podman info --format 'rootless={{.Host.Security.Rootless}}' 2>/dev/null || true

# --- image ---------------------------------------------------------------------
podman pull "${IMAGE}" >/dev/null
echo "image: ${IMAGE} present"

# --- quadlet unit ---------------------------------------------------------------
mkdir -p "${HOME}/.config/containers/systemd"
install -m 0644 "${STAGE}/apertureshift-web.container" \
  "${HOME}/.config/containers/systemd/apertureshift-web.container"
systemctl --user daemon-reload
systemctl --user enable apertureshift-web.service >/dev/null 2>&1 || true
systemctl --user restart apertureshift-web.service

# --- verify on loopback -----------------------------------------------------------
ok=""
for _ in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:${PORT}/" -o /tmp/as-index.html 2>/dev/null; then ok=1; break; fi
  sleep 1
done
if [ -z "${ok}" ]; then
  systemctl --user --no-pager status apertureshift-web.service | head -20 >&2 || true
  fail "container did not answer on 127.0.0.1:${PORT}"
fi
grep -q "Ultima" /tmp/as-index.html || fail "Ultima marker missing from served /"
curl -fsS "http://127.0.0.1:${PORT}/games.html" -o /tmp/as-games.html || fail "games shelf did not answer"
grep -q "Road Card" /tmp/as-games.html || fail "XP Road Card missing from served /games.html"
curl -fsS "http://127.0.0.1:${PORT}/ultima/" -o /tmp/as-ultima.html || fail "workstation did not answer at /ultima/"
grep -q "ULTIMA" /tmp/as-ultima.html || fail "workstation marker missing from served /ultima/"
code=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}/ultima/bux.wasm")
[ "${code}" = "200" ] || fail "ultima/bux.wasm returned ${code}"
served_wasm_sha=$(curl -fsS "http://127.0.0.1:${PORT}/ultima/bux.wasm" | sha256sum | awk '{print $1}')
staged_wasm_sha=$(sha256sum "${SITE}/ultima/bux.wasm" | awk '{print $1}')
[ "${served_wasm_sha}" = "${staged_wasm_sha}" ] || fail "served bux.wasm sha ${served_wasm_sha} != staged ${staged_wasm_sha}"
echo "workstation: /ultima/ serves, bux.wasm sha256=${served_wasm_sha}"
code=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${PORT}/word-home.html")
[ "${code}" = "200" ] || fail "word-home.html returned ${code}"
code404=$(curl -s -o /tmp/as-404.html -w '%{http_code}' "http://127.0.0.1:${PORT}/no-such-road-daily-better-check")
[ "${code404}" = "404" ] || fail "missing page returned ${code404}, expected 404"
served404_sha=$(sha256sum /tmp/as-404.html | awk '{print $1}')
staged404_sha=$(sha256sum "${SITE}/404.html" | awk '{print $1}')
[ "${served404_sha}" = "${staged404_sha}" ] || fail "served 404 sha ${served404_sha} != staged ${staged404_sha}"
echo "404 page: styled error page serves on missing paths (sha256=${served404_sha})"
served_sha=$(sha256sum /tmp/as-index.html | awk '{print $1}')
staged_sha=$(sha256sum "${SITE}/index.html" | awk '{print $1}')
[ "${served_sha}" = "${staged_sha}" ] || fail "served index sha ${served_sha} != staged ${staged_sha}"
echo "CONTAINER_OK port=${PORT} index_sha256=${served_sha}"

# --- cutover hint -------------------------------------------------------------------
if ! grep -q "127.0.0.1:${PORT}" /etc/nginx/sites-enabled/apertureshift.com 2>/dev/null; then
  cat <<MSG

Container is live on loopback but the public vhost still serves the old
docroot. One-time cutover (Will, sudo):

  sudo cp ${STAGE}/apertureshift.com.vhost /etc/nginx/sites-enabled/apertureshift.com && sudo nginx -t && sudo systemctl reload nginx

Rollback (restores the old docroot serving):

  sudo cp ${STAGE}/apertureshift.com.vhost.orig /etc/nginx/sites-enabled/apertureshift.com && sudo nginx -t && sudo systemctl reload nginx
MSG
fi
