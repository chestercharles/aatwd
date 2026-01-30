#!/bin/bash

# AATWD Monitor - Watch the Ralph Loop in action

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Create directories if they don't exist (in case monitor starts before run.sh)
mkdir -p state logs/iterations logs/agents logs/reflections logs/pivots research specs product

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

show_state() {
    echo -e "${YELLOW}━━━ Current State ━━━${NC}"
    echo ""

    if [ -f "state/iteration.txt" ]; then
        echo -e "Iteration: ${GREEN}$(cat state/iteration.txt)${NC}"
    else
        echo -e "Iteration: ${RED}not started${NC}"
    fi

    if [ -f "state/phase.txt" ]; then
        PHASE=$(cat state/phase.txt)
        case $PHASE in
            research) echo -e "Phase: ${CYAN}$PHASE${NC} [1/5]" ;;
            define)   echo -e "Phase: ${CYAN}$PHASE${NC} [2/5]" ;;
            design)   echo -e "Phase: ${CYAN}$PHASE${NC} [3/5]" ;;
            build)    echo -e "Phase: ${CYAN}$PHASE${NC} [4/5]" ;;
            polish)   echo -e "Phase: ${CYAN}$PHASE${NC} [5/5]" ;;
            complete) echo -e "Phase: ${GREEN}$PHASE${NC} [DONE]" ;;
            *)        echo -e "Phase: ${RED}$PHASE${NC}" ;;
        esac
    fi
    echo ""
}

show_context() {
    echo -e "${YELLOW}━━━ Persistent Context ━━━${NC}"
    echo ""
    if [ -f "state/context.md" ]; then
        cat state/context.md | head -20
    else
        echo "(no context yet)"
    fi
    echo ""
}

show_progress() {
    echo -e "${YELLOW}━━━ Recent Progress ━━━${NC}"
    echo ""
    if [ -f "state/progress.md" ]; then
        tail -20 state/progress.md
    else
        echo "(no progress yet)"
    fi
    echo ""
}

show_learnings() {
    echo -e "${YELLOW}━━━ Recent Learnings ━━━${NC}"
    echo ""
    if [ -f "state/learnings.md" ]; then
        tail -12 state/learnings.md
    else
        echo "(no learnings yet)"
    fi
    echo ""
}

show_narrative() {
    echo -e "${YELLOW}━━━ Latest Thinking ━━━${NC}"
    echo ""
    if [ -f "logs/narrative.md" ]; then
        # Show the last narrative entry (last 8 lines after last ---)
        tail -10 logs/narrative.md | head -8
    else
        echo "(no narrative yet)"
    fi
    echo ""
}

show_predictions() {
    if [ -f "logs/predictions.md" ]; then
        # Check if there's actual content beyond the header
        CONTENT=$(grep -v "^#" logs/predictions.md | grep -v "^$" | grep -v "^\-\-\-" | head -5)
        if [ -n "$CONTENT" ]; then
            echo -e "${YELLOW}━━━ Current Prediction ━━━${NC}"
            echo ""
            echo "$CONTENT"
            echo ""
        fi
    fi
}

show_highlights() {
    if [ -f "logs/highlights.md" ]; then
        # Count actual highlight entries
        HIGHLIGHT_COUNT=$(grep -c "^### " logs/highlights.md 2>/dev/null || echo "0")
        if [ "$HIGHLIGHT_COUNT" -gt 0 ]; then
            echo -e "${YELLOW}━━━ Recent Highlights ($HIGHLIGHT_COUNT) ━━━${NC}"
            echo ""
            # Show last 2 highlights
            grep -A1 "^### " logs/highlights.md | tail -6
            echo ""
        fi
    fi
}

show_pivots() {
    PIVOT_COUNT=$(find logs/pivots -type f -name "*.md" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$PIVOT_COUNT" -gt 0 ]; then
        echo -e "${YELLOW}━━━ Pivots (${PIVOT_COUNT}) ━━━${NC}"
        echo ""
        ls -t logs/pivots/*.md 2>/dev/null | head -3 | while read f; do
            echo -e "  ${CYAN}$(basename "$f" .md)${NC}"
            # Show the "New Direction" line if present
            grep -A1 "## New Direction" "$f" 2>/dev/null | tail -1 | sed 's/^/    /'
        done
        echo ""
    fi
}

show_workspace() {
    echo -e "${YELLOW}━━━ Workspace ━━━${NC}"
    echo ""

    echo -e "${BLUE}Research:${NC} $(find research -type f 2>/dev/null | wc -l | tr -d ' ') files"
    echo -e "${BLUE}Specs:${NC} $(find specs -type f 2>/dev/null | wc -l | tr -d ' ') files"
    echo -e "${BLUE}Product:${NC} $(find product -type f 2>/dev/null | wc -l | tr -d ' ') files"
    echo -e "${BLUE}Iterations:${NC} $(find logs/iterations -type f 2>/dev/null | wc -l | tr -d ' ') logged"
    echo -e "${BLUE}Agent dispatches:${NC} $(find logs/agents -type f 2>/dev/null | wc -l | tr -d ' ') logged"
    echo ""

    if [ -d "product" ] && [ "$(ls -A product 2>/dev/null)" ]; then
        echo -e "${BLUE}Product files:${NC}"
        find product -type f 2>/dev/null | head -10 | while read f; do
            echo "  $f"
        done
        TOTAL=$(find product -type f 2>/dev/null | wc -l | tr -d ' ')
        if [ "$TOTAL" -gt 10 ]; then
            echo "  ... and $((TOTAL - 10)) more"
        fi
    fi
    echo ""
}

show_agents() {
    echo -e "${YELLOW}━━━ Recent Agent Dispatches ━━━${NC}"
    echo ""
    if [ -d "logs/agents" ] && [ "$(ls -A logs/agents 2>/dev/null)" ]; then
        ls -t logs/agents/*.md 2>/dev/null | head -5 | while read f; do
            BASENAME=$(basename "$f" .md)
            # Extract success status if present
            if grep -q "Success: yes" "$f" 2>/dev/null; then
                echo -e "  ${GREEN}✓${NC} $BASENAME"
            elif grep -q "Success: no" "$f" 2>/dev/null; then
                echo -e "  ${RED}✗${NC} $BASENAME"
            elif grep -q "Success: partial" "$f" 2>/dev/null; then
                echo -e "  ${YELLOW}◐${NC} $BASENAME"
            else
                echo -e "  ${CYAN}…${NC} $BASENAME (in progress)"
            fi
        done
    else
        echo "  (no agents dispatched yet)"
    fi
    echo ""
}

show_work_packages() {
    if [ -f "state/work_packages.json" ]; then
        echo -e "${YELLOW}━━━ Parallel Work Packages ━━━${NC}"
        echo ""
        if command -v jq &> /dev/null; then
            jq -r '.packages[] | "  [\(.id)] \(.name): \(.owns | join(", "))"' state/work_packages.json 2>/dev/null
        else
            cat state/work_packages.json | head -20
        fi
        echo ""
    fi
}

show_latest_iteration() {
    echo -e "${YELLOW}━━━ Latest Iteration Output ━━━${NC}"
    echo ""
    LATEST=$(ls -t logs/iterations/*.md 2>/dev/null | head -1)
    if [ -n "$LATEST" ]; then
        echo -e "${BLUE}$LATEST${NC}"
        echo ""
        tail -30 "$LATEST"
    else
        echo "(no iterations yet)"
    fi
}

show_prd() {
    echo -e "${YELLOW}━━━ PRD Status ━━━${NC}"
    echo ""
    if [ -f "state/prd.json" ]; then
        # Try to parse with jq if available, otherwise just cat
        if command -v jq &> /dev/null; then
            PRODUCT=$(jq -r '.product_name // "not defined"' state/prd.json)
            STATUS=$(jq -r '.status // "unknown"' state/prd.json)
            FEATURES=$(jq -r '.features | length' state/prd.json)
            VERIFIED=$(jq -r '.verification.passed // false' state/prd.json)
            LAST_VERIFY=$(jq -r '.verification.last_run // "never"' state/prd.json)

            echo -e "Product: ${GREEN}$PRODUCT${NC}"
            echo -e "Status: ${CYAN}$STATUS${NC}"
            echo -e "Features defined: ${CYAN}$FEATURES${NC}"

            if [ "$VERIFIED" = "true" ]; then
                echo -e "Verification: ${GREEN}✓ PASSED${NC} ($LAST_VERIFY)"
            else
                echo -e "Verification: ${RED}✗ NOT PASSED${NC} ($LAST_VERIFY)"
            fi
        else
            cat state/prd.json | head -15
        fi
    else
        echo "(no PRD yet)"
    fi
    echo ""
}

# Main display
while true; do
    clear
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║          AATWD - Agents All The Way Down                   ║${NC}"
    echo -e "${CYAN}║                   Ralph Loop Monitor                       ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo -e "  ${GREEN}$(date)${NC}"
    echo ""

    show_state
    show_predictions
    show_narrative
    show_highlights
    show_pivots
    show_prd
    show_workspace
    show_work_packages
    show_agents
    show_learnings
    show_progress

    echo ""
    echo -e "${CYAN}[Refreshing every 3s - Ctrl+C to exit]${NC}"
    echo -e "${CYAN}[Use ./tail-iteration.sh for live iteration output]${NC}"

    sleep 3
done
