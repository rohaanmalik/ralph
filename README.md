# Ralph

Autonomous AI agent loop that runs until all PRD items are complete.

Adapted for **OpenCode** (default) and **Claude**. Original by [snarktank](https://github.com/snarktank/ralph), based on [Geoffrey Huntley's Ralph pattern](https://ghuntley.com/ralph/).

## How It Works

```
~/ralph/                      ← Global scripts (install once)
    ├── ralph.sh
    ├── prompt.md
    └── setup-chrome.sh

~/projects/app1/.ralph/       ← Project-specific PRD + progress
    ├── prd.json
    └── progress.txt

~/projects/app2/.ralph/       ← Each project has its own
    ├── prd.json
    └── progress.txt
```

## Prerequisites

- [OpenCode](https://github.com/opencode-ai/opencode) or [Claude CLI](https://docs.anthropic.com/en/docs/claude-code/cli-usage)
- `jq` (`brew install jq`)
- [agent-browser](https://github.com/nicobytes/agent-browser) for frontend testing

## Install (Once)

```bash
git clone https://github.com/rohaanmalik/ralph.git ~/ralph
chmod +x ~/ralph/*.sh

# Optional: Add to PATH
echo 'export PATH="$HOME/ralph:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

## Usage

### Initialize a Project

```bash
# From anywhere
~/ralph/ralph.sh ~/projects/my-app --init

# Or if ralph is in PATH
ralph.sh ~/projects/my-app --init
```

This creates:
```
my-app/
└── .ralph/
    ├── prd.json       # Edit this with your feature
    └── progress.txt
```

### Run Ralph

```bash
# Run in specific project
ralph.sh ~/projects/my-app

# Run in current directory
cd ~/projects/my-app
ralph.sh .

# With options
ralph.sh . --ai=claude --max=20
```

### Options

| Option | Description |
|--------|-------------|
| `--ai=opencode` | Use OpenCode (default) |
| `--ai=claude` | Use Claude |
| `--max=N` | Max iterations (default: 10) |
| `--init` | Initialize `.ralph/` in project |
| `--help` | Show help |

## Workflow

### 1. Initialize

```bash
ralph.sh ~/projects/my-app --init
```

### 2. Edit PRD

```bash
vim ~/projects/my-app/.ralph/prd.json
```

Define your feature as small, atomic user stories:

```json
{
  "project": "MyApp",
  "branchName": "ralph/add-auth",
  "description": "Add user authentication",
  "userStories": [
    {
      "id": "US-001",
      "title": "Add users table",
      "description": "As a developer, I need a users table.",
      "acceptanceCriteria": [
        "Create users table with id, email, password_hash",
        "Migration runs successfully",
        "Typecheck passes"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

### 3. Run

```bash
ralph.sh ~/projects/my-app
```

Ralph will:
1. Create feature branch
2. Pick highest priority story with `passes: false`
3. Implement it
4. Run quality checks
5. Commit if passing
6. Mark story `passes: true`
7. Append learnings to `progress.txt`
8. Repeat until done

### 4. New Feature

Just edit `.ralph/prd.json` with a new `branchName`. Ralph auto-archives the old run.

## Project .gitignore

Add to your project's `.gitignore`:

```
.ralph/progress.txt
.ralph/archive/
.ralph/.last-branch
```

Keep `prd.json` tracked - it's your feature spec.

## Browser Testing

For frontend stories:

```bash
# Start Chrome with remote debugging
~/ralph/setup-chrome.sh

# Ralph uses agent-browser to verify UI:
agent-browser --cdp 9222 open http://localhost:3000
agent-browser --cdp 9222 snapshot -i
agent-browser --cdp 9222 screenshot verify.png
```

## Critical Concepts

### Small Stories

Each story must complete in ONE iteration. If too big, split it.

**Good:** Add a column, create a component, update an endpoint
**Bad:** "Build the dashboard", "Add authentication"

### Fresh Context Per Iteration

Each iteration = new AI instance. Memory persists only via:
- Git history
- `.ralph/progress.txt`
- `.ralph/prd.json`

### Auto-Archive

When you change `branchName` in `prd.json`, Ralph archives the previous run to `.ralph/archive/`.

## Roadmap

- [ ] DSPy integration for prompt optimization
- [ ] Enhanced planning phase
- [ ] Evaluation metrics

## Credits

- Original: [snarktank/ralph](https://github.com/snarktank/ralph)
- Pattern: [Geoffrey Huntley](https://ghuntley.com/ralph/)
