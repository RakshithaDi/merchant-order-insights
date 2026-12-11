#!/bin/zsh
set -euo pipefail

DEVICE="ADFA2B3D-E6AA-48C2-822D-4202DDA79FE6"
BUNDLE="lk.curfox.merchantOrderInsights"
OUT="/Users/ideahub/Documents/merchant-order-insights/docs/screenshots"
mkdir -p "$OUT"

LAST=""
while true; do
  CONTAINER="$(xcrun simctl get_app_container "$DEVICE" "$BUNDLE" data 2>/dev/null || true)"
  if [[ -n "$CONTAINER" ]]; then
    REQ="$CONTAINER/Documents/screenshot_request"
    if [[ -f "$REQ" ]]; then
      NAME="$(tr -d '[:space:]' < "$REQ")"
      if [[ -n "$NAME" && "$NAME" != "$LAST" ]]; then
        sleep 0.25
        xcrun simctl io "$DEVICE" screenshot "$OUT/${NAME}.png"
        print -r -- "$NAME" > "$CONTAINER/Documents/screenshot_done"
        LAST="$NAME"
        print -r -- "captured $NAME"
      fi
    fi
  fi
  if [[ -f /tmp/merchant-screenshot-stop ]]; then
    break
  fi
  sleep 0.2
done
