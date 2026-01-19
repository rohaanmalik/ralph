# Ralph

Autonomous AI agent loop for OpenCode/Claude.

## Structure

```
~/ralph/                    → Global scripts
~/.claude/commands/         → Claude slash commands (/prd, /ralph-convert)
<project>/.ralph/           → Project-specific PRD and progress
```

## Commands

```bash
~/ralph/install.sh              # One-time setup
ralph.sh <project> --init       # Initialize project
ralph.sh <project>              # Run loop (opencode)
ralph.sh <project> --ai=claude  # Run loop (claude)
```

## Flow

1. `/prd <feature>` → Creates `tasks/prd-*.md`
2. `/ralph-convert <file>` → Creates `.ralph/prd.json`
3. `ralph.sh <project>` → Autonomous implementation loop
