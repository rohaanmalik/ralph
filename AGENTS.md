# Ralph - Autonomous AI Agent Loop

Adapted for OpenCode and Claude. Original by [snarktank](https://github.com/snarktank/ralph), based on [Geoffrey Huntley's Ralph pattern](https://ghuntley.com/ralph/).

## Commands

```bash
./ralph.sh                          # Run with opencode (default), 10 iterations
./ralph.sh --ai=claude              # Run with claude
./ralph.sh --max=20                 # Run 20 iterations
./ralph.sh --ai=claude --max=5      # Claude, 5 iterations

./setup-chrome.sh                   # Launch Chrome with remote debugging for browser testing
```

## Key Files

| File | Purpose |
|------|---------|
| `ralph.sh` | Main loop - spawns fresh AI instances per iteration |
| `prompt.md` | Instructions given to each AI instance |
| `prd.json` | User stories with `passes` status |
| `progress.txt` | Append-only learnings for future iterations |
| `skills/` | Reference docs for PRD creation and conversion |
| `planning/` | Future: DSPy optimization and planning tools |

## How It Works

1. Each iteration spawns a **fresh AI instance** with clean context
2. AI reads `prd.json`, picks next incomplete story, implements it
3. On success: commits, marks story `passes: true`, appends to `progress.txt`
4. Loop continues until all stories pass or max iterations reached
5. Memory persists via git history, `progress.txt`, and `prd.json`

## Critical Concepts

### Small Stories
Each story must complete in ONE iteration (one context window). If too big, split it.

**Right-sized:** Add a database column, create a UI component, update a server action
**Too big:** "Build the entire dashboard", "Add authentication"

### Browser Testing
Frontend stories require verification using `agent-browser --cdp 9222`. Chrome must be running with remote debugging (use `setup-chrome.sh`).

### AGENTS.md Updates
After each iteration, update relevant AGENTS.md files with discovered patterns. This knowledge persists for future iterations and human developers.
