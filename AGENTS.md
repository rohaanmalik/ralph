# Ralph - Autonomous AI Agent Loop

Global scripts, project-local PRDs.

## Structure

```
~/ralph/                      ← You are here (global install)
    ├── ralph.sh              ← Main entry point
    ├── prompt.md             ← AI instructions
    ├── setup-chrome.sh       ← Browser testing helper
    └── skills/               ← Reference docs

~/projects/any-project/       ← Any project you work on
    └── .ralph/               ← Created by --init
        ├── prd.json          ← Feature stories
        ├── progress.txt      ← Learnings (auto)
        └── archive/          ← Old runs (auto)
```

## Commands

```bash
ralph.sh <project> --init           # Initialize project
ralph.sh <project>                  # Run with opencode
ralph.sh <project> --ai=claude      # Run with claude
ralph.sh <project> --max=20         # 20 iterations
./setup-chrome.sh                   # Start Chrome for browser testing
```

## How It Works

1. `ralph.sh` reads `prompt.md` and sends it to the AI
2. AI reads `.ralph/prd.json` from the target project
3. AI implements one story, commits, updates `prd.json`
4. Loop repeats until all stories `passes: true`
