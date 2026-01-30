#!/bin/bash

# Watch the current/latest iteration output in real-time

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "Watching for iteration logs..."
echo "Press Ctrl+C to stop"
echo ""

# Watch for new iteration files and tail them
while true; do
    LATEST=$(ls -t logs/iterations/*.md 2>/dev/null | head -1)
    if [ -n "$LATEST" ]; then
        echo "=== Tailing: $LATEST ==="
        tail -f "$LATEST" &
        TAIL_PID=$!

        # Wait for a new file to appear
        CURRENT="$LATEST"
        while [ "$CURRENT" = "$LATEST" ]; do
            sleep 1
            LATEST=$(ls -t logs/iterations/*.md 2>/dev/null | head -1)
        done

        # New iteration started, kill old tail and loop
        kill $TAIL_PID 2>/dev/null
        echo ""
        echo "=== New iteration detected ==="
        echo ""
    else
        sleep 1
    fi
done
