#!/bin/bash

# Reset AATWD to fresh state
# WARNING: This deletes all progress!

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "This will delete ALL progress and reset to a fresh state."
echo "Directories that will be cleared:"
echo "  - state/"
echo "  - research/"
echo "  - specs/"
echo "  - product/"
echo "  - logs/"
echo ""
read -p "Are you sure? (type 'yes' to confirm): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo "Resetting..."

rm -rf state/*
rm -rf research/*
rm -rf specs/*
rm -rf product/*
rm -rf logs/*

echo "Done. Run ./run.sh to start fresh."
