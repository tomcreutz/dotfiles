#!/usr/bin/env bash
# Called by Sunshine's global prep-cmd.
#   sunshine-display.sh start  -> virtual display at client resolution, desk monitor off
#   sunshine-display.sh stop   -> desk monitor back, virtual display off
# Sunshine provides SUNSHINE_CLIENT_WIDTH / _HEIGHT / _FPS from Moonlight's settings.
set -u
log() { echo "[sunshine-display] $*" >&2; }

case "${1:-}" in
start)
    w="${SUNSHINE_CLIENT_WIDTH:-1920}"
    h="${SUNSHINE_CLIENT_HEIGHT:-1080}"
    fps="${SUNSHINE_CLIENT_FPS:-60}"
    # Make sure the headless output exists (e.g. after a Hyprland crash/restart).
    if ! hyprctl monitors all | grep -q "^Monitor SUNSHINE-1 "; then
        hyprctl output create headless SUNSHINE-1
        sleep 0.5
    fi
    log "enabling SUNSHINE-1 at ${w}x${h}@${fps}"
    hyprctl eval "sunshine(${w}, ${h}, ${fps})"
    # Give the compositor a moment so capture sees the final output layout.
    sleep 1
    ;;
stop)
    log "restoring physical monitor"
    hyprctl eval "sunshine()"
    ;;
*)
    echo "usage: $0 start|stop" >&2
    exit 1
    ;;
esac
