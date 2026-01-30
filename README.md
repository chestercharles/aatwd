# AATWD - Agents All The Way Down

An autonomous product development system using the **Ralph Loop** pattern. A PM agent researches markets, identifies problems, designs solutions, and deploys engineering agents to build software products - all without human intervention.

## Quick Start

```bash
# Terminal 1: Run the loop
./run.sh

# Terminal 2: Monitor progress
./monitor.sh
```

## The Ralph Loop

Instead of one long-running session that accumulates context rot, AATWD runs Claude in a loop:

```
┌─────────────────────────────────────────────────┐
│                   Ralph Loop                     │
│                                                  │
│   ┌─────────────┐     ┌─────────────────────┐   │
│   │ Read State  │────▶│ Do ONE Thing        │   │
│   └─────────────┘     └─────────────────────┘   │
│          ▲                      │               │
│          │                      ▼               │
│   ┌─────────────┐     ┌─────────────────────┐   │
│   │ Loop/Restart│◀────│ Update State, Exit  │   │
│   └─────────────┘     └─────────────────────┘   │
│                                                  │
│   Memory persists in FILES, not context         │
└─────────────────────────────────────────────────┘
```

Each iteration:
1. Starts with fresh context (no rot)
2. Reads state from filesystem
3. Does ONE meaningful action
4. Updates state for next iteration
5. Exits

## Scripts

| Script | Purpose |
|--------|---------|
| `./run.sh` | Start the Ralph Loop |
| `./monitor.sh` | Live dashboard showing state, progress, learnings |
| `./follow-story.sh` | Watch the PM's narrative unfold (best for following the story) |
| `./tail-iteration.sh` | Watch current iteration output in real-time |
| `./view-agent.sh [N]` | View a specific agent dispatch log |
| `./reset.sh` | Reset to fresh state (deletes all progress) |

## Directory Structure

```
aatwd/
├── run.sh                  # The Ralph Loop
├── monitor.sh              # Live dashboard
├── prompts/
│   └── pm_iteration.md     # PM agent prompt (single iteration)
├── state/                  # Persistent memory (survives restarts)
│   ├── phase.txt           # Current phase
│   ├── iteration.txt       # Iteration counter
│   ├── progress.md         # What's been accomplished
│   ├── context.md          # Problem, customer, solution
│   ├── learnings.md        # Hypotheses tested, insights gained
│   ├── guardrails.md       # Mistakes to avoid, patterns that work
│   ├── prd.json            # Product requirements document
│   ├── agent_counter.txt   # Counter for agent dispatches
│   └── work_packages.json  # Parallel work assignments (when building)
├── research/               # Market research outputs
├── specs/                  # Product specifications
│   ├── architecture.md     # System architecture (Tech Lead creates)
│   ├── interfaces.md       # Interface contracts
│   └── verification.md     # How to verify the product works
├── product/                # The actual product being built
└── logs/
    ├── iterations/         # Log of each iteration
    ├── agents/             # Full dispatch logs for each agent
    ├── reflections/        # Periodic reflection checkpoints
    └── pivots/             # Documentation when direction changes
```

## Phases

1. **research** - Explore markets, trends, problems
2. **define** - Define customer persona and problem statement
3. **design** - Design solution, write specs, create architecture
4. **build** - Deploy engineering agents to implement features
5. **polish** - Documentation, testing, final validation
6. **complete** - Done! Product is ready.

**Phases are not one-way.** The PM can go back to earlier phases if it learns something that changes its understanding.

## Key Features

### Resilient Execution
- Continues on individual iteration failures
- Circuit breaker after 5 consecutive failures
- All output logged to files

### Learning & Reflection
- Every iteration logs what was learned
- Reflection checkpoint every 10 iterations
- Pivot protocol for changing direction

### Parallel Builds
- Tech Lead agent defines work boundaries
- Multiple engineers run simultaneously
- Integration review after parallel work

### Full Observability
- Every agent dispatch logged in full
- Monitor shows state, PRD, learnings, progress
- Can trace any decision back to its source

### Verification
- PM runs code after each build (doesn't trust agent reports)
- Phase transitions gated on verification passing

## Requirements

- Claude Code CLI (`claude`) installed and authenticated
- Internet access for market research

## The Story Experience

AATWD is designed to be watched. The PM doesn't just execute - it thinks out loud.

### Story Files

| File | What It Contains |
|------|------------------|
| `logs/narrative.md` | The PM's thinking in real-time - what they're considering, why they're making choices |
| `logs/predictions.md` | What the PM predicted they'd build early on - and how reality evolved |
| `logs/highlights.md` | Notable moments - breakthroughs, pivots, surprises, insights |

### Who Is the PM?

The PM is a builder - someone who makes things exist that didn't exist before. They're:

- **Relentlessly curious** - Can't help but ask "why?" and "what if?"
- **Impact-focused** - Building to help real people with real problems
- **Creative** - Looking for elegant solutions, not just obvious ones
- **Excited but not frivolous** - Loves the work, takes it seriously
- **Noble but not precious** - Feels the work matters, doesn't get dramatic about it

### Best Way to Watch

```bash
# Terminal 1: Run the loop
./run.sh

# Terminal 2: Follow the story (recommended)
./follow-story.sh

# Terminal 3 (optional): Full dashboard
./monitor.sh
```

## Warning

This runs with `--dangerously-skip-permissions`. The agents have full autonomy.
