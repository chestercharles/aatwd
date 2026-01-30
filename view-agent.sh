#!/bin/bash

# View a specific agent dispatch log in detail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ -z "$1" ]; then
    echo "Usage: ./view-agent.sh [agent_number or filename]"
    echo ""
    echo "Available agent logs:"
    ls -1 logs/agents/*.md 2>/dev/null | while read f; do
        echo "  $(basename "$f" .md)"
    done
    exit 1
fi

# Find the file
if [ -f "logs/agents/$1.md" ]; then
    FILE="logs/agents/$1.md"
elif [ -f "logs/agents/$1" ]; then
    FILE="logs/agents/$1"
else
    # Try to match by number prefix
    FILE=$(ls logs/agents/${1}*.md 2>/dev/null | head -1)
fi

if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
    echo "Agent log not found: $1"
    exit 1
fi

# Display with syntax highlighting if bat is available, otherwise less
if command -v bat &> /dev/null; then
    bat --language=markdown "$FILE"
else
    less "$FILE"
fi
