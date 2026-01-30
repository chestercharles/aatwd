#!/bin/bash

# Follow the PM's story - watch their thinking unfold in real-time

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║          AATWD - Following the Story                       ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Watching the PM's narrative unfold..."
echo "Press Ctrl+C to stop"
echo ""
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Wait for narrative file to exist
while [ ! -f "logs/narrative.md" ]; do
    echo "Waiting for narrative to start..."
    sleep 2
done

# Tail the narrative and highlights together
tail -f logs/narrative.md &
NARRATIVE_PID=$!

# Also watch for highlights
if [ -f "logs/highlights.md" ]; then
    tail -f logs/highlights.md &
    HIGHLIGHTS_PID=$!
fi

# Wait for Ctrl+C
trap "kill $NARRATIVE_PID 2>/dev/null; kill $HIGHLIGHTS_PID 2>/dev/null; exit 0" SIGINT
wait
