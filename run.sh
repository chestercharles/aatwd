#!/bin/bash

# AATWD - Agents All The Way Down
# Ralph Loop Implementation
#
# Each iteration:
# 1. Starts with fresh context
# 2. Reads state from filesystem
# 3. Does ONE thing
# 4. Updates state
# 5. Exits
#
# Memory persists in files, not context.

# NOTE: We intentionally do NOT use 'set -e' because we want the loop
# to continue even if an individual iteration fails.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Check if claude CLI is available
if ! command -v claude &> /dev/null; then
    echo "ERROR: 'claude' command not found."
    echo "Please install Claude Code CLI: https://docs.anthropic.com/claude-code"
    exit 1
fi

# Check if prompts file exists
if [ ! -f "prompts/pm_iteration.md" ]; then
    echo "ERROR: prompts/pm_iteration.md not found."
    echo "Make sure you're running from the AATWD directory."
    exit 1
fi

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

# Initialize directories
mkdir -p state research specs product logs/iterations logs/agents logs/reflections logs/pivots

# Initialize state files if they don't exist
if [ ! -f "state/phase.txt" ]; then
    echo "research" > state/phase.txt
fi

if [ ! -f "state/progress.md" ]; then
    cat > state/progress.md << 'EOF'
# Progress Log

## Completed Actions
(none yet)

## Key Milestones
(none yet)
EOF
fi

if [ ! -f "state/guardrails.md" ]; then
    cat > state/guardrails.md << 'EOF'
# Guardrails

## Mistakes to Avoid
(none yet - will be populated as we learn)

## Patterns That Work
(none yet)

## Technical Constraints
(none yet)

## Verification Failures
(track errors encountered during verification so we don't repeat them)
EOF
fi

if [ ! -f "state/learnings.md" ]; then
    cat > state/learnings.md << 'EOF'
# Learnings Log

This is where we capture what we learn throughout the journey.
Every iteration should add something here - even small insights matter.

## Hypotheses & Experiments
(Track what we're testing and what we learn)

## Key Insights
(The big "aha" moments that shaped our direction)

---

EOF
fi

if [ ! -f "state/context.md" ]; then
    cat > state/context.md << 'EOF'
# Persistent Context

## Problem Domain
(not yet defined)

## Target Customer
(not yet defined)

## Core Value Proposition
(not yet defined)

## Technical Stack
(not yet decided)
EOF
fi

if [ ! -f "state/prd.json" ]; then
    cat > state/prd.json << 'EOF'
{
  "product_name": null,
  "problem_statement": null,
  "target_customer": null,
  "value_proposition": null,
  "features": [],
  "technical_requirements": [],
  "success_criteria": [],
  "status": "not_started",
  "verification": {
    "last_run": null,
    "passed": false,
    "issues": []
  }
}
EOF
fi

if [ ! -f "state/agent_counter.txt" ]; then
    echo "0" > state/agent_counter.txt
fi

# Initialize narrative and highlights logs
if [ ! -f "logs/narrative.md" ]; then
    cat > logs/narrative.md << 'EOF'
# The Journey

This is the PM's thinking out loud - what's going through their head as they work.

---

EOF
fi

if [ ! -f "logs/highlights.md" ]; then
    cat > logs/highlights.md << 'EOF'
# Highlights

Notable moments from the journey.

---

EOF
fi

if [ ! -f "logs/predictions.md" ]; then
    cat > logs/predictions.md << 'EOF'
# Predictions

What the PM predicted they would build, and why.

---

EOF
fi

# Iteration counter
ITERATION=0
if [ -f "state/iteration.txt" ]; then
    ITERATION=$(cat state/iteration.txt)
fi

echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║          AATWD - Agents All The Way Down                   ║${NC}"
echo -e "${CYAN}║              Ralph Loop Implementation                     ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "Starting from iteration: ${GREEN}$ITERATION${NC}"
echo -e "Current phase: ${GREEN}$(cat state/phase.txt)${NC}"
echo ""
echo -e "Monitor with: ${YELLOW}./monitor.sh${NC}"
echo -e "Stop with: ${YELLOW}Ctrl+C${NC}"
echo ""
echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
echo ""

# Track consecutive failures for circuit breaker
CONSECUTIVE_FAILURES=0
MAX_CONSECUTIVE_FAILURES=5

# Track phase for transition detection
PREVIOUS_PHASE=""
if [ -f "state/phase.txt" ]; then
    PREVIOUS_PHASE=$(cat state/phase.txt)
fi

# Phase transition announcements
announce_phase_transition() {
    local from=$1
    local to=$2
    local iteration=$3

    echo ""
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}   PHASE TRANSITION: ${YELLOW}$from${GREEN} → ${YELLOW}$to${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"

    case $to in
        define)
            echo -e "  ${GREEN}✓${NC} Research complete. Found a problem worth solving."
            echo -e "  ${CYAN}→${NC} Now defining WHO has this problem and WHY it matters."
            ;;
        design)
            echo -e "  ${GREEN}✓${NC} Problem defined. We know who we're building for."
            echo -e "  ${CYAN}→${NC} Now designing the solution. What will we build?"
            ;;
        build)
            echo -e "  ${GREEN}✓${NC} Design complete. We have a plan."
            echo -e "  ${CYAN}→${NC} Time to build. Deploying engineering agents."
            ;;
        polish)
            echo -e "  ${GREEN}✓${NC} Build complete. Features implemented."
            echo -e "  ${CYAN}→${NC} Final polish. Documentation, testing, validation."
            ;;
        complete)
            echo -e "  ${GREEN}✓${NC} Polish complete. Product is ready."
            echo -e "  ${CYAN}→${NC} WE DID IT. See logs/final_report.md for the full story."
            ;;
        research)
            echo -e "  ${YELLOW}↺${NC} Going back to research."
            echo -e "  ${CYAN}→${NC} We learned something that changed our understanding."
            ;;
    esac

    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo ""

    # Log the transition
    echo "### Phase Transition at Iteration $iteration" >> logs/highlights.md
    echo "$from → $to" >> logs/highlights.md
    echo "" >> logs/highlights.md
}

# The Ralph Loop
while true; do
    ITERATION=$((ITERATION + 1))
    echo "$ITERATION" > state/iteration.txt

    PHASE=$(cat state/phase.txt)
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Check for phase transition
    if [ -n "$PREVIOUS_PHASE" ] && [ "$PHASE" != "$PREVIOUS_PHASE" ]; then
        announce_phase_transition "$PREVIOUS_PHASE" "$PHASE" "$ITERATION"
    fi
    PREVIOUS_PHASE="$PHASE"
    LOG_FILE="logs/iterations/iteration_$(printf '%04d' $ITERATION).md"

    # Check if this is a reflection iteration (every 10 iterations)
    IS_REFLECTION="false"
    if [ $((ITERATION % 10)) -eq 0 ]; then
        IS_REFLECTION="true"
    fi

    echo -e "${GREEN}[$TIMESTAMP]${NC} Iteration ${CYAN}$ITERATION${NC} | Phase: ${YELLOW}$PHASE${NC}"
    if [ "$IS_REFLECTION" = "true" ]; then
        echo -e "  ${YELLOW}(Reflection checkpoint)${NC}"
    fi

    # Check for completion
    if [ "$PHASE" = "complete" ]; then
        echo ""
        echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
        echo -e "${GREEN}   PRODUCT COMPLETE!${NC}"
        echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
        echo ""
        echo "Final report: logs/final_report.md"
        echo "Product: product/"
        exit 0
    fi

    # Build the prompt with runtime context prepended
    RUNTIME_CONTEXT="[RUNTIME CONTEXT - Read this first!]
Current iteration: $ITERATION
Current phase: $PHASE
Is reflection checkpoint: $IS_REFLECTION (if true, this iteration should be a reflection)
Timestamp: $TIMESTAMP
[END RUNTIME CONTEXT]

"
    FULL_PROMPT="${RUNTIME_CONTEXT}$(cat prompts/pm_iteration.md)"

    # Run one iteration with fresh context
    claude --dangerously-skip-permissions \
        -p "$FULL_PROMPT" \
        2>&1 | tee "$LOG_FILE"

    EXIT_CODE=${PIPESTATUS[0]}

    # Log iteration result
    echo "" >> "$LOG_FILE"
    echo "---" >> "$LOG_FILE"
    echo "Exit code: $EXIT_CODE" >> "$LOG_FILE"
    echo "Timestamp: $TIMESTAMP" >> "$LOG_FILE"

    # Handle errors
    if [ $EXIT_CODE -ne 0 ]; then
        CONSECUTIVE_FAILURES=$((CONSECUTIVE_FAILURES + 1))
        echo -e "${RED}[ERROR] Iteration $ITERATION failed with exit code $EXIT_CODE${NC}"
        echo "Failure logged. Consecutive failures: $CONSECUTIVE_FAILURES"

        # Log the failure
        echo "ITERATION FAILED - Exit code: $EXIT_CODE" >> state/guardrails.md

        # Circuit breaker
        if [ $CONSECUTIVE_FAILURES -ge $MAX_CONSECUTIVE_FAILURES ]; then
            echo ""
            echo -e "${RED}════════════════════════════════════════════════════════════${NC}"
            echo -e "${RED}   CIRCUIT BREAKER: $MAX_CONSECUTIVE_FAILURES consecutive failures${NC}"
            echo -e "${RED}   Stopping to prevent runaway errors.${NC}"
            echo -e "${RED}   Check logs/iterations/ for details.${NC}"
            echo -e "${RED}════════════════════════════════════════════════════════════${NC}"
            exit 1
        fi
    else
        # Reset failure counter on success
        CONSECUTIVE_FAILURES=0
    fi

    # Brief pause between iterations (prevents hammering)
    sleep 2

    echo ""
done
