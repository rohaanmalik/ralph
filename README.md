# Ralph

Autonomous AI agent loop that runs until all PRD items are complete.

Adapted for **OpenCode** (default) and **Claude**. Original by [snarktank](https://github.com/snarktank/ralph), based on [Geoffrey Huntley's Ralph pattern](https://ghuntley.com/ralph/).

## Install

```bash
git clone https://github.com/rohaanmalik/ralph.git ~/ralph
~/ralph/install.sh
source ~/.zshrc  # or restart terminal
```

This installs:
- `ralph.sh` → Run Ralph on any project
- `/prd` → Claude command to create PRDs
- `/ralph-convert` → Claude command to convert PRDs to JSON

## Quick Start

```bash
# 1. Initialize a project
ralph.sh ~/projects/my-app --init

# 2. Create a PRD (interactive Claude session)
cd ~/projects/my-app
claude
> /prd add user authentication with email and password

# 3. Convert PRD to Ralph format
> /ralph-convert tasks/prd-user-auth.md
> exit

# 4. Run Ralph
ralph.sh ~/projects/my-app
```

## The Complete Flow

### Phase 1: Create PRD (Interactive)

```
$ claude

You: /prd add user authentication with email/password

Claude: I'll help create a PRD. A few questions:

  1. What is the primary goal?
     A. New user signup
     B. Existing user login  
     C. Both
     
  2. What scope?
     A. Backend only
     B. Frontend only
     C. Full stack

You: 1C, 2C

Claude: Created tasks/prd-user-auth.md
```

### Phase 2: Convert to Ralph Format (Interactive)

```
You: /ralph-convert tasks/prd-user-auth.md

Claude: Converting PRD to Ralph format...
  - Split into 5 smaller stories
  - Ordered by dependencies
  - Added verification criteria
  
Created .ralph/prd.json

You: exit
```

### Phase 3: Run Ralph (Autonomous)

```
$ ralph.sh ~/projects/my-app

═══════════════════════════════════════════════════════════════
  Ralph Iteration 1 of 10
═══════════════════════════════════════════════════════════════

[AI reads .ralph/prd.json]
[AI implements US-001: Add users table]
[AI runs typecheck - passes]
[AI commits: "feat: US-001 - Add users table"]
[AI marks US-001 passes: true]

═══════════════════════════════════════════════════════════════
  Ralph Iteration 2 of 10
═══════════════════════════════════════════════════════════════

[AI implements US-002: Create auth service]
...

Ralph completed all tasks!
```

### Phase 4: Review & Merge

```bash
git log --oneline
# a1b2c3d feat: US-005 - Add login page
# b2c3d4e feat: US-004 - Add signup page
# ...

git push origin ralph/user-auth
gh pr create --title "Add user authentication"
```

## Architecture

```
GLOBAL (install once)                PROJECT (per project)
─────────────────────                ────────────────────

~/ralph/                             ~/projects/my-app/
├── ralph.sh                         ├── .ralph/
├── prompt.md                        │   ├── prd.json        ← Feature stories
├── setup-chrome.sh                  │   └── progress.txt    ← Learnings
├── install.sh                       ├── tasks/
└── skills/                          │   └── prd-*.md        ← Human-readable PRDs
    ├── prd.md                       └── src/
    └── ralph-convert.md

~/.claude/commands/                  
├── prd.md          → /prd           
└── ralph-convert.md → /ralph-convert
```

## Usage

```bash
ralph.sh <project> [options]

Options:
  --init         Initialize .ralph/ in project
  --ai=opencode  Use OpenCode (default)
  --ai=claude    Use Claude
  --max=N        Max iterations (default: 10)
  --help         Show help
```

## Browser Testing

For UI stories, Ralph uses `agent-browser` with your existing Chrome:

```bash
# Start Chrome with remote debugging
~/ralph/setup-chrome.sh

# Ralph will verify UI changes:
agent-browser --cdp 9222 open http://localhost:3000
agent-browser --cdp 9222 snapshot -i
agent-browser --cdp 9222 screenshot verify.png
```

## Key Concepts

### Small Stories

Each story must complete in ONE iteration. Ralph has no memory between iterations.

**Good:** Add a column, create a component, update an endpoint  
**Bad:** "Build the dashboard", "Add authentication"

### Memory

Between iterations, Ralph remembers via:
- Git history (commits)
- `.ralph/progress.txt` (learnings)
- `.ralph/prd.json` (which stories are done)

### Auto-Archive

When you change `branchName` in prd.json, Ralph archives the previous run to `.ralph/archive/`.

## Project .gitignore

Add to your project:

```
.ralph/progress.txt
.ralph/archive/
.ralph/.last-branch
```

Keep `.ralph/prd.json` tracked - it's your feature spec.

## Roadmap

- [ ] DSPy integration for prompt optimization
- [ ] Enhanced planning phase
- [ ] Evaluation metrics

## Credits

- [snarktank/ralph](https://github.com/snarktank/ralph)
- [Geoffrey Huntley](https://ghuntley.com/ralph/)
