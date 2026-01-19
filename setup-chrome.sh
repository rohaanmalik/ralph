#!/bin/bash
# Launch Chrome with remote debugging for agent-browser integration

CHROME_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
CDP_PORT=9222

if pgrep -f "remote-debugging-port=$CDP_PORT" > /dev/null 2>&1; then
  echo "Chrome already running with remote debugging on port $CDP_PORT"
  exit 0
fi

if [ ! -f "$CHROME_PATH" ]; then
  echo "Error: Chrome not found at $CHROME_PATH"
  echo "Please install Google Chrome or update the path in this script"
  exit 1
fi

echo "Launching Chrome with remote debugging on port $CDP_PORT..."
"$CHROME_PATH" --remote-debugging-port=$CDP_PORT &

sleep 2
echo "Chrome ready. agent-browser can now connect via: --cdp $CDP_PORT"
