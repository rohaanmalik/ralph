#!/bin/bash
# Ralph - Autonomous AI agent loop
# Global script that operates on any project with a .ralph/ directory
# Usage: ralph.sh [project_path] [--ai=opencode|claude] [--max=N] [--init]

set -e

AI_TOOL="opencode"
MAX_ITERATIONS=10
PROJECT_PATH=""
INIT_MODE=false

print_help() {
  echo "Ralph - Autonomous AI agent loop"
  echo ""
  echo "Usage: ralph.sh [project_path] [options]"
  echo ""
  echo "Arguments:"
  echo "  project_path   Path to project (default: current directory)"
  echo ""
  echo "Options:"
  echo "  --ai=TOOL      AI tool: opencode (default) or claude"
  echo "  --max=N        Maximum iterations (default: 10)"
  echo "  --init         Initialize .ralph/ in project (creates prd.json template)"
  echo "  --help, -h     Show this help message"
  echo ""
  echo "Examples:"
  echo "  ralph.sh                          # Run in current dir with opencode"
  echo "  ralph.sh ~/projects/my-app        # Run in specified project"
  echo "  ralph.sh . --ai=claude --max=20   # Current dir, claude, 20 iterations"
  echo "  ralph.sh ~/projects/new --init    # Initialize .ralph/ in new project"
  echo ""
  echo "Project structure:"
  echo "  your-project/"
  echo "  └── .ralph/"
  echo "      ├── prd.json       # Your feature stories (you edit this)"
  echo "      ├── progress.txt   # Auto-generated learnings"
  echo "      └── archive/       # Auto-archived old runs"
}

for arg in "$@"; do
  case $arg in
    --ai=*)
      AI_TOOL="${arg#*=}"
      ;;
    --max=*)
      MAX_ITERATIONS="${arg#*=}"
      ;;
    --init)
      INIT_MODE=true
      ;;
    --help|-h)
      print_help
      exit 0
      ;;
    --*)
      echo "Unknown option: $arg"
      echo "Use --help for usage information"
      exit 1
      ;;
    *)
      if [ -z "$PROJECT_PATH" ]; then
        PROJECT_PATH="$arg"
      else
        echo "Error: Multiple project paths specified"
        exit 1
      fi
      ;;
  esac
done

if [[ "$AI_TOOL" != "opencode" && "$AI_TOOL" != "claude" ]]; then
  echo "Error: Invalid AI tool '$AI_TOOL'. Must be 'opencode' or 'claude'."
  exit 1
fi

if [ -z "$PROJECT_PATH" ]; then
  PROJECT_PATH="."
fi

PROJECT_PATH="$(cd "$PROJECT_PATH" 2>/dev/null && pwd)" || {
  echo "Error: Project path does not exist: $PROJECT_PATH"
  exit 1
}

RALPH_DIR="$PROJECT_PATH/.ralph"
PRD_FILE="$RALPH_DIR/prd.json"
PROGRESS_FILE="$RALPH_DIR/progress.txt"
ARCHIVE_DIR="$RALPH_DIR/archive"
LAST_BRANCH_FILE="$RALPH_DIR/.last-branch"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$INIT_MODE" = true ]; then
  if [ -d "$RALPH_DIR" ]; then
    echo "Error: .ralph/ already exists in $PROJECT_PATH"
    exit 1
  fi
  
  echo "Initializing Ralph in $PROJECT_PATH..."
  mkdir -p "$RALPH_DIR"
  
  cat > "$PRD_FILE" << 'EOF'
{
  "project": "MyProject",
  "branchName": "ralph/feature-name",
  "description": "Feature description here",
  "userStories": [
    {
      "id": "US-001",
      "title": "First story title",
      "description": "As a user, I want X so that Y.",
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2",
        "Typecheck passes"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
EOF

  cat > "$PROGRESS_FILE" << EOF
# Ralph Progress Log
Initialized: $(date)
---
EOF

  echo ""
  echo "Created:"
  echo "  $RALPH_DIR/"
  echo "  ├── prd.json      # Edit this with your feature stories"
  echo "  └── progress.txt"
  echo ""
  echo "Next steps:"
  echo "  1. Edit $PRD_FILE with your feature"
  echo "  2. Run: ralph.sh $PROJECT_PATH"
  echo ""
  echo "Add to your .gitignore:"
  echo "  .ralph/progress.txt"
  echo "  .ralph/archive/"
  echo "  .ralph/.last-branch"
  exit 0
fi

if [ ! -d "$RALPH_DIR" ]; then
  echo "Error: No .ralph/ directory found in $PROJECT_PATH"
  echo ""
  echo "Initialize with: ralph.sh $PROJECT_PATH --init"
  exit 1
fi

if [ ! -f "$PRD_FILE" ]; then
  echo "Error: No prd.json found in $RALPH_DIR"
  exit 1
fi

if [ -f "$PRD_FILE" ] && [ -f "$LAST_BRANCH_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  LAST_BRANCH=$(cat "$LAST_BRANCH_FILE" 2>/dev/null || echo "")
  
  if [ -n "$CURRENT_BRANCH" ] && [ -n "$LAST_BRANCH" ] && [ "$CURRENT_BRANCH" != "$LAST_BRANCH" ]; then
    DATE=$(date +%Y-%m-%d)
    FOLDER_NAME=$(echo "$LAST_BRANCH" | sed 's|^ralph/||')
    ARCHIVE_FOLDER="$ARCHIVE_DIR/$DATE-$FOLDER_NAME"
    
    echo "Archiving previous run: $LAST_BRANCH"
    mkdir -p "$ARCHIVE_FOLDER"
    [ -f "$PRD_FILE" ] && cp "$PRD_FILE" "$ARCHIVE_FOLDER/"
    [ -f "$PROGRESS_FILE" ] && cp "$PROGRESS_FILE" "$ARCHIVE_FOLDER/"
    echo "   Archived to: $ARCHIVE_FOLDER"
    
    echo "# Ralph Progress Log" > "$PROGRESS_FILE"
    echo "Started: $(date)" >> "$PROGRESS_FILE"
    echo "---" >> "$PROGRESS_FILE"
  fi
fi

if [ -f "$PRD_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  if [ -n "$CURRENT_BRANCH" ]; then
    echo "$CURRENT_BRANCH" > "$LAST_BRANCH_FILE"
  fi
fi

if [ ! -f "$PROGRESS_FILE" ]; then
  echo "# Ralph Progress Log" > "$PROGRESS_FILE"
  echo "Started: $(date)" >> "$PROGRESS_FILE"
  echo "---" >> "$PROGRESS_FILE"
fi

if ! pgrep -f "remote-debugging-port=9222" > /dev/null 2>&1; then
  echo ""
  echo "Note: Chrome not running with remote debugging."
  echo "For browser testing, run: $SCRIPT_DIR/setup-chrome.sh"
  echo ""
fi

echo "Starting Ralph"
echo "  Project: $PROJECT_PATH"
echo "  AI Tool: $AI_TOOL"
echo "  Max iterations: $MAX_ITERATIONS"
echo ""

for i in $(seq 1 $MAX_ITERATIONS); do
  echo ""
  echo "═══════════════════════════════════════════════════════"
  echo "  Ralph Iteration $i of $MAX_ITERATIONS"
  echo "═══════════════════════════════════════════════════════"
  
  PROMPT_CONTENT=$(cat "$SCRIPT_DIR/prompt.md")
  
  case "$AI_TOOL" in
    opencode)
      OUTPUT=$(cd "$PROJECT_PATH" && opencode run "$PROMPT_CONTENT" 2>&1 | tee /dev/stderr) || true
      ;;
    claude)
      OUTPUT=$(cd "$PROJECT_PATH" && claude -p --dangerously-skip-permissions "$PROMPT_CONTENT" 2>&1 | tee /dev/stderr) || true
      ;;
  esac
  
  if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
    echo ""
    echo "Ralph completed all tasks!"
    echo "Completed at iteration $i of $MAX_ITERATIONS"
    exit 0
  fi
  
  echo "Iteration $i complete. Continuing..."
  sleep 2
done

echo ""
echo "Ralph reached max iterations ($MAX_ITERATIONS) without completing all tasks."
echo "Check $PROGRESS_FILE for status."
exit 1
