#!/usr/bin/env bash
# =============================================================================
# Amnezia Web Panel - one-shot VPS update
#   git pull  ->  pip install (only if requirements changed)  ->
#   keep the panel reachable on 0.0.0.0  ->  restart the service
#
# Usage (run as root / with sudo):
#   sudo bash scripts/vps_update.sh                # update + ensure 0.0.0.0 bind
#   sudo bash scripts/vps_update.sh --no-bind-all  # update only (keep current bind)
#   sudo bash scripts/vps_update.sh --check        # only report if an update exists
#   curl -sSL <raw-url>/scripts/vps_update.sh | sudo bash   # any path, auto-locates repo
#
# Environment overrides:
#   SERVICE_NAME=amnezia-panel        # systemd unit name
#
# Designed for a checkout that tracks origin/main (no local commits). Every
# step is idempotent, so running it twice in a row is harmless.
# =============================================================================
set -euo pipefail

SERVICE="${SERVICE_NAME:-amnezia-panel}"
MODE="${1:-update}"

# Resolve the repository directory so the same command works on any host and
# any path (repo in /root, /home/<user>, ...):
#   1) the script's own location  (`bash scripts/vps_update.sh`)
#   2) the systemd unit WorkingDirectory  (also when piped: `curl ... | bash`)
#   3) a search of the usual home roots
APP_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ]; then
    APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null && pwd || true)"
fi
if [ -z "${APP_DIR:-}" ] || [ ! -d "$APP_DIR/.git" ]; then
    APP_DIR="$(systemctl show -p WorkingDirectory --value "$SERVICE" 2>/dev/null || true)"
    APP_DIR="${APP_DIR// /}"
fi
if [ -z "${APP_DIR:-}" ] || [ ! -d "$APP_DIR/.git" ]; then
    APP_DIR="$(ls -d /root/Amnezia-Web-Panel /home/*/Amnezia-Web-Panel 2>/dev/null | head -n1 || true)"
fi

c_green='\033[0;32m'; c_yellow='\033[1;33m'; c_red='\033[0;31m'; c_reset='\033[0m'
say()  { printf "${c_green}%s${c_reset}\n" "$*"; }
warn() { printf "${c_yellow}%s${c_reset}\n" "$*"; }
die()  { printf "${c_red}%s${c_reset}\n" "$*" >&2; exit 1; }

if [ -z "${APP_DIR:-}" ] || [ ! -d "$APP_DIR/.git" ]; then
    die "Cannot locate the Amnezia-Web-Panel checkout. Set SERVICE_NAME to the panel's systemd unit, or run: curl -sSL <raw-url>/scripts/vps_update.sh | sudo bash"
fi
if [ "$(id -u)" -ne 0 ]; then
    die "Please run with sudo or as root: sudo bash scripts/vps_update.sh"
fi

cd "$APP_DIR"
git config --global --add safe.directory "$APP_DIR" 2>/dev/null || true
# The checkout may be owned by a non-root user while this runs as root
# (e.g. repo in /home/<user>, root shell). Restore ownership after writing
# so the service (which may run as that user) keeps its access.
REPO_USER="$(stat -c '%U' "$APP_DIR" 2>/dev/null || echo root)"

say "Repository : $APP_DIR"
say "Service    : $SERVICE"

git fetch origin main --quiet || die "git fetch failed (check network / remote)."
LOCAL="$(git rev-parse HEAD)"
REMOTE="$(git rev-parse origin/main)"

if [ "$LOCAL" = "$REMOTE" ]; then
    say "Already up to date ($(git rev-parse --short HEAD))."
else
    say "Update available: $(git rev-parse --short "$LOCAL") -> $(git rev-parse --short "$REMOTE")"
    if [ "$MODE" = "--check" ]; then
        exit 0
    fi

    REQ_CHANGED=""
    if git diff --name-only "$LOCAL" "$REMOTE" | grep -qx 'requirements.txt'; then
        REQ_CHANGED="1"
    fi

    say "Pulling origin/main ..."
    git pull --ff-only origin main

    if [ -n "$REQ_CHANGED" ] && [ -x venv/bin/pip ]; then
        say "requirements.txt changed -> installing Python dependencies"
        venv/bin/pip install -q -r requirements.txt
    fi

    if [ -n "${REPO_USER:-}" ] && [ "$REPO_USER" != "root" ]; then
        chown -R "${REPO_USER}:${REPO_USER}" "$APP_DIR" 2>/dev/null || true
    fi
fi

if [ "$MODE" = "--check" ]; then
    exit 0
fi

# Upstream now binds the panel to 127.0.0.1 by default. A persistent systemd
# drop-in keeps it reachable on 0.0.0.0 across updates and restarts. Skip it
# with --no-bind-all (e.g. when a reverse proxy on the host handles exposure).
if [ "$MODE" != "--no-bind-all" ]; then
    say "Ensuring panel listens on all interfaces (0.0.0.0)"
    mkdir -p "/etc/systemd/system/${SERVICE}.service.d"
    cat > "/etc/systemd/system/${SERVICE}.service.d/bind.conf" <<'EOF'
[Service]
Environment=PANEL_BIND_ALL_INTERFACES=1
EOF
fi

say "Reloading systemd and restarting $SERVICE ..."
systemctl daemon-reload
systemctl restart "$SERVICE"
sleep 1

if systemctl is-active --quiet "$SERVICE"; then
    say "Service is running."
else
    warn "Service is NOT active. Recent logs:"
    journalctl -u "$SERVICE" -n 40 --no-pager || true
    exit 1
fi

# uvicorn may need a moment (SSL cert load, storage bootstrap) before it binds.
say "Waiting for the panel to bind ..."
BOUND=""
for _ in $(seq 1 15); do
    BOUND="$(ss -tlnp 2>/dev/null | grep -iE 'python|:(5000|5001)\b' || true)"
    [ -n "$BOUND" ] && break
    sleep 1
done

if [ -n "$BOUND" ]; then
    say "Listening ports:"
    printf '%s\n' "$BOUND"
else
    warn "No listening socket detected (ss may be missing, or the panel uses another port)."
    warn "Check: journalctl -u $SERVICE -n 60 --no-pager | grep -i 'running on'"
fi

say "Done. Version: $(git describe --tags --always 2>/dev/null || git rev-parse --short HEAD)"
say "If the panel is unreachable, check the firewall (ufw) and Settings -> SSL panel port."
