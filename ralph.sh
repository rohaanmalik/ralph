#!/bin/bash
# Ralph - Autonomous AI agent loop
# Adapted for OpenCode and Claude (original by snarktank, based on Geoffrey Huntley's pattern)
# Usage: ./ralph.sh [--ai=opencode|claude] [--max=N]

set -e

# Default values
AI_TOOL="opencode"
MAX_ITERATIONS=10

# Parse arguments
for arg in "$@"; do
  case $arg in
    --ai=*)
      AI_TOOL="${arg#*=}"
      ;;
    --max=*)
      MAX_ITERATIONS="${arg#*=}"
      ;;
    --help|-h)
      echo "Ralph - Autonomous AI agent loop"
      echo ""
      echo "Usage: ./ralph.sh [--ai=opencode|claude] [--max=N]"
      echo ""
      echo "Options:"
      echo "  --ai=TOOL    AI tool to use: opencode (default) or claude"
      echo "  --max=N      Maximum iterations (default: 10)"
      echo "  --help, -h   Show this help message"
      echo ""
      echo "Examples:"
      echo "  ./ralph.sh                     # opencode, 10 iterations"
      echo "  ./ralph.sh --ai=claude         # claude, 10 iterations"
      echo "  ./ralph.sh --max=20            # opencode, 20 iterations"
      echo "  ./ralph.sh --ai=claude --max=5 # claude, 5 iterations"
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg"
      echo "Use --help for usage information"
      exit 1
      ;;
  esac
done

# Validate AI tool
if [[ "$AI_TOOL" != "opencode" && "$AI_TOOL" != "claude" ]]; then
  echo "Error: Invalid AI tool '$AI_TOOL'. Must be 'opencode' or 'claude'."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRD_FILE="$SCRIPT_DIR/prd.json"
PROGRESS_FILE="$SCRIPT_DIR/progress.txt"
ARCHIVE_DIR="$SCRIPT_DIR/archive"
LAST_BRANCH_FILE="$SCRIPT_DIR/.last-branch"

# Archive previous run if branch changed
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
    
    # Reset progress file for new run
    echo "# Ralph Progress Log" > "$PROGRESS_FILE"
    echo "Started: $(date)" >> "$PROGRESS_FILE"
    echo "---" >> "$PROGRESS_FILE"
  fi
fi

# Track current branch
if [ -f "$PRD_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  if [ -n "$CURRENT_BRANCH" ]; then
    echo "$CURRENT_BRANCH" > "$LAST_BRANCH_FILE"
  fi
fi

# Initialize progress file if it doesn't exist
if [ ! -f "$PROGRESS_FILE" ]; then
  echo "# Ralph Progress Log" > "$PROGRESS_FILE"
  echo "Started: $(date)" >> "$PROGRESS_FILE"
  echo "---" >> "$PROGRESS_FILE"
fi

# Check for Chrome CDP if browser testing might be needed
if ! pgrep -f "remote-debugging-port=9222" > /dev/null 2>&1; then
  echo ""
  echo "Warning: Chrome not running with remote debugging."
  echo "For browser testing, run: ./setup-chrome.sh"
  echo ""
fi

echo "Starting Ralph"
echo "  AI Tool: $AI_TOOL"
echo "  Max iterations: $MAX_ITERATIONS"
echo ""

for i in $(seq 1 $MAX_ITERATIONS); do
  echo ""
  echo "═══════════════════════════════════════════════════════"
  echo "  Ralph Iteration $i of $MAX_ITERATIONS"
  echo "═══════════════════════════════════════════════════════"
  
  PROMPT_CONTENT=$(cat "$SCRIPT_DIR/prompt.md")
  
  # Run the selected AI tool
  case "$AI_TOOL" in
    opencode)
      OUTPUT=$(opencode run "$PROMPT_CONTENT" 2>&1 | tee /dev/stderr) || true
      ;;
    claude)
      OUTPUT=$(claude -p --dangerously-skip-permissions "$PROMPT_CONTENT" 2>&1 | tee /dev/stderr) || true
      ;;
  esac
  
  # Check for completion signal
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
