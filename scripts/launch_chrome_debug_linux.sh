#!/bin/bash
# Launch Google Chrome / Chromium / Brave / Edge on Linux with Chrome DevTools
# Protocol enabled and open TradingView web at tradingview.com/chart.
#
# Usage: ./scripts/launch_chrome_debug_linux.sh [port] [url]
#
# Uses an isolated user-data-dir so it does not disturb your normal Chrome
# profile. Chrome refuses --remote-debugging-port when run against an already
# running profile, so a separate profile dir is required.

PORT="${1:-9222}"
URL="${2:-https://www.tradingview.com/chart/}"
PROFILE_DIR="${TRADINGVIEW_MCP_CHROME_PROFILE:-$HOME/.tradingview-mcp-chrome}"

CANDIDATES=(
  "/usr/bin/google-chrome"
  "/usr/bin/google-chrome-stable"
  "/usr/bin/chromium"
  "/usr/bin/chromium-browser"
  "/snap/bin/chromium"
  "/opt/google/chrome/chrome"
  "/usr/bin/brave-browser"
  "/usr/bin/microsoft-edge"
)

APP=""
for loc in "${CANDIDATES[@]}"; do
  if [ -x "$loc" ]; then APP="$loc"; break; fi
done

if [ -z "$APP" ]; then
  for bin in google-chrome google-chrome-stable chromium chromium-browser brave-browser microsoft-edge chrome; do
    found=$(command -v "$bin" 2>/dev/null || true)
    if [ -n "$found" ]; then APP="$found"; break; fi
  done
fi

if [ -z "$APP" ]; then
  echo "Error: no Chrome/Chromium/Brave/Edge found on PATH." >&2
  echo "Install one or launch manually:" >&2
  echo "  /path/to/chrome --remote-debugging-port=$PORT --user-data-dir=$PROFILE_DIR $URL" >&2
  exit 1
fi

mkdir -p "$PROFILE_DIR"

echo "Found: $APP"
echo "Launching with --remote-debugging-port=$PORT ..."
echo "Profile dir: $PROFILE_DIR"
"$APP" \
  --remote-debugging-port="$PORT" \
  --user-data-dir="$PROFILE_DIR" \
  --no-first-run \
  --no-default-browser-check \
  "$URL" &
CHROME_PID=$!
echo "PID: $CHROME_PID"

echo "Waiting for CDP..."
for i in $(seq 1 20); do
  if curl -s "http://localhost:$PORT/json/version" > /dev/null 2>&1; then
    echo "CDP ready at http://localhost:$PORT"
    curl -s "http://localhost:$PORT/json/version" | python3 -m json.tool 2>/dev/null || curl -s "http://localhost:$PORT/json/version"
    exit 0
  fi
  sleep 1
done

echo "Warning: CDP not responding after 20s. Chrome may still be loading." >&2
