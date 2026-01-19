#!/bin/bash
# Install Ralph and its Claude skills

set -e

RALPH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Ralph..."
echo ""

chmod +x "$RALPH_DIR/ralph.sh"
chmod +x "$RALPH_DIR/setup-chrome.sh"

mkdir -p ~/.claude/commands

if [ -f ~/.claude/commands/prd.md ]; then
  echo "  ~/.claude/commands/prd.md already exists, skipping"
else
  cp "$RALPH_DIR/skills/prd.md" ~/.claude/commands/
  echo "  Installed /prd command"
fi

if [ -f ~/.claude/commands/ralph-convert.md ]; then
  echo "  ~/.claude/commands/ralph-convert.md already exists, skipping"
else
  cp "$RALPH_DIR/skills/ralph-convert.md" ~/.claude/commands/
  echo "  Installed /ralph-convert command"
fi

echo ""
echo "Adding ralph to PATH..."

SHELL_RC=""
if [ -f ~/.zshrc ]; then
  SHELL_RC=~/.zshrc
elif [ -f ~/.bashrc ]; then
  SHELL_RC=~/.bashrc
fi

if [ -n "$SHELL_RC" ]; then
  if grep -q "ralph" "$SHELL_RC" 2>/dev/null; then
    echo "  PATH already configured in $SHELL_RC"
  else
    echo "" >> "$SHELL_RC"
    echo "# Ralph - autonomous AI agent loop" >> "$SHELL_RC"
    echo "export PATH=\"$RALPH_DIR:\$PATH\"" >> "$SHELL_RC"
    echo "  Added to $SHELL_RC"
  fi
else
  echo "  Could not find .zshrc or .bashrc"
  echo "  Manually add: export PATH=\"$RALPH_DIR:\$PATH\""
fi

echo ""
echo "Installation complete!"
echo ""
echo "Usage:"
echo "  source $SHELL_RC              # Reload shell (or restart terminal)"
echo "  ralph.sh <project> --init     # Initialize a project"
echo "  ralph.sh <project>            # Run Ralph"
echo ""
echo "Claude commands available:"
echo "  /prd <feature>                # Create a PRD"
echo "  /ralph-convert <prd-file>     # Convert PRD to .ralph/prd.json"
