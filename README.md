# Ralph

Autonomous AI agent loop that runs until all PRD items are complete.

Adapted for **OpenCode** (default) and **Claude**. Original by [snarktank](https://github.com/snarktank/ralph), based on [Geoffrey Huntley's Ralph pattern](https://ghuntley.com/ralph/).

## Prerequisites

- [OpenCode](https://github.com/opencode-ai/opencode) or [Claude CLI](https://docs.anthropic.com/en/docs/claude-code/cli-usage) installed
- `jq` installed (`brew install jq` on macOS)
- [agent-browser](https://github.com/nicobytes/agent-browser) for frontend testing
- A git repository for your project

## Setup

Copy ralph files into your project:

```bash
mkdir -p scripts/ralph
cp ~/ralph/ralph.sh scripts/ralph/
cp ~/ralph/prompt.md scripts/ralph/
cp ~/ralph/setup-chrome.sh scripts/ralph/
chmod +x scripts/ralph/*.sh
```

## Usage

```bash
./scripts/ralph/ralph.sh                     # opencode, 10 iterations
./scripts/ralph/ralph.sh --ai=claude         # claude, 10 iterations
./scripts/ralph/ralph.sh --max=20            # opencode, 20 iterations
./scripts/ralph/ralph.sh --ai=claude --max=5 # claude, 5 iterations
```

## Workflow

### 1. Create a PRD

Use the PRD skill guide (`skills/prd/SKILL.md`) to generate a detailed requirements document.

Save to `tasks/prd-[feature-name].md`.

### 2. Convert PRD to Ralph format

Use the Ralph converter guide (`skills/ralph/SKILL.md`) to convert the markdown PRD to JSON.

Creates `prd.json` with user stories structured for autonomous execution.

### 3. Run Ralph

```bash
./scripts/ralph/ralph.sh
```

Ralph will:
1. Create a feature branch (from PRD `branchName`)
2. Pick the highest priority story where `passes: false`
3. Implement that single story
4. Run quality checks (typecheck, tests)
5. Commit if checks pass
6. Update `prd.json` to mark story as `passes: true`
7. Append learnings to `progress.txt`
8. Repeat until all stories pass or max iterations reached

## Browser Testing

For frontend stories, Ralph uses `agent-browser` to verify UI changes in your actual Chrome browser (with all your cookies/sessions).

```bash
# Start Chrome with remote debugging
./scripts/ralph/setup-chrome.sh

# Ralph will use commands like:
agent-browser --cdp 9222 open http://localhost:3000
agent-browser --cdp 9222 snapshot -i
agent-browser --cdp 9222 screenshot verification.png
```

## Key Files

| File | Purpose |
|------|---------|
| `ralph.sh` | Main loop - spawns fresh AI instances |
| `prompt.md` | Instructions given to each AI instance |
| `prd.json` | User stories with `passes` status |
| `progress.txt` | Append-only learnings for future iterations |
| `setup-chrome.sh` | Launch Chrome with remote debugging |

## Critical Concepts

### Each Iteration = Fresh Context

Each iteration spawns a **new AI instance** with clean context. Memory persists only via:
- Git history (commits from previous iterations)
- `progress.txt` (learnings and context)
- `prd.json` (which stories are done)

### Small Stories

Each PRD item should be small enough to complete in one context window.

**Right-sized:**
- Add a database column and migration
- Add a UI component to an existing page
- Update a server action with new logic

**Too big (split these):**
- "Build the entire dashboard"
- "Add authentication"
- "Refactor the API"

### AGENTS.md Updates

After each iteration, Ralph updates relevant `AGENTS.md` files with learnings. Future iterations (and human developers) benefit from discovered patterns and gotchas.

## Roadmap

- [ ] DSPy integration for prompt optimization
- [ ] Enhanced planning phase before execution
- [ ] Evaluation metrics and feedback loops

## Credits

- Original Ralph: [snarktank/ralph](https://github.com/snarktank/ralph)
- Pattern: [Geoffrey Huntley](https://ghuntley.com/ralph/)
- OpenCode: [opencode-ai/opencode](https://github.com/opencode-ai/opencode)
