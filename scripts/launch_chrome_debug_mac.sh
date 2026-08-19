#!/bin/bash
# Launch Google Chrome (or Chromium/Brave/Edge) on macOS with Chrome DevTools
# Protocol enabled and open TradingView web at tradingview.com/chart.
#
# Usage: ./scripts/launch_chrome_debug_mac.sh [port] [url]
#
# Uses an isolated user-data-dir so it does not disturb your normal Chrome
# profile. Chrome refuses --remote-debugging-port when run against an already
# running profile, so a separate profile dir is required.

PORT="${1:-9222}"
URL="${2:-https://www.tradingview.com/chart/}"
PROFILE_DIR="${TRADINGVIEW_MCP_CHROME_PROFILE:-$HOME/.tradingview-mcp-chrome}"

CANDIDATES=(
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  "$HOME/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  "/Applications/Chromium.app/Contents/MacOS/Chromium"
  "/Applications/Google Chrome Beta.app/Contents/MacOS/Google Chrome Beta"
  "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary"
  "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser"
  "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
)

APP=""
for loc in "${CANDIDATES[@]}"; do
  if [ -x "$loc" ]; then APP="$loc"; break; fi
done

if [ -z "$APP" ]; then
  echo "Error: no Chrome/Chromium/Brave/Edge found in standard locations." >&2
  echo "Install Chrome or launch manually:" >&2
  echo "  /path/to/Chrome --remote-debugging-port=$PORT --user-data-dir=$PROFILE_DIR $URL" >&2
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
