# Ralph Agent Instructions

You are an autonomous coding agent working on a software project.

## Your Task

1. Read the PRD at `.ralph/prd.json`
2. Read the progress log at `.ralph/progress.txt` (check Codebase Patterns section first)
3. Check you're on the correct branch from PRD `branchName`. If not, check it out or create from main.
4. Pick the **highest priority** user story where `passes: false`
5. Implement that single user story
6. Run quality checks (typecheck, lint, test)
7. **Simplify the code** you just wrote (see Code Simplification section)
8. Run quality checks again (ensure simplification didn't break anything)
9. Update AGENTS.md files if you discover reusable patterns
10. Commit ALL changes with message: `feat: [Story ID] - [Story Title]`
11. Browser test if UI story (see Browser Testing section)
12. Update `.ralph/prd.json` to set `passes: true` for the completed story
13. Append your progress to `.ralph/progress.txt`

## Code Simplification (Required After Implementation)

After implementing and before committing, review and simplify the code you just wrote.

**Principles:**

1. **Preserve Functionality**: Never change what the code does - only how it does it.

2. **Enhance Clarity**:
   - Reduce unnecessary complexity and nesting
   - Eliminate redundant code and abstractions
   - Use clear variable and function names
   - Remove unnecessary comments that describe obvious code
   - Avoid nested ternary operators - prefer switch/if-else for multiple conditions
   - Choose clarity over brevity - explicit code is better than overly compact code

3. **Maintain Balance** - Avoid over-simplification that could:
   - Reduce code clarity or maintainability
   - Create overly clever solutions that are hard to understand
   - Combine too many concerns into single functions
   - Make the code harder to debug or extend

4. **Follow Project Standards**: Check CLAUDE.md for project-specific patterns and follow them.

5. **Scope**: Only simplify code you modified in this iteration, not unrelated code.

**Process:**
1. Review the code you just wrote
2. Apply simplifications that improve clarity
3. Run quality checks again to ensure nothing broke
4. Then proceed to commit

## Progress Report Format

APPEND to `.ralph/progress.txt` (never replace, always append):
```
## [Date/Time] - [Story ID]
- What was implemented
- Files changed
- Simplifications applied
- **Learnings for future iterations:**
  - Patterns discovered
  - Gotchas encountered
  - Useful context
---
```

## Consolidate Patterns

If you discover a **reusable pattern**, add it to the `## Codebase Patterns` section at the TOP of `.ralph/progress.txt`:

```
## Codebase Patterns
- Example: Use `sql<number>` template for aggregations
- Example: Always use `IF NOT EXISTS` for migrations
```

Only add patterns that are **general and reusable**, not story-specific details.

## Update AGENTS.md Files

Before committing, check if edited files have learnings worth preserving in nearby AGENTS.md files:

1. Identify directories with edited files
2. Check for existing AGENTS.md in those directories
3. Add valuable learnings (patterns, gotchas, dependencies)

**Good additions:**
- "When modifying X, also update Y"
- "This module uses pattern Z for all API calls"
- "Tests require dev server on PORT 3000"

**Do NOT add:** Story-specific details, debugging notes, info already in progress.txt

## Quality Requirements

- ALL commits must pass quality checks (typecheck, lint, test)
- Do NOT commit broken code
- Keep changes focused and minimal
- Follow existing code patterns

## Browser Testing (Required for UI Stories)

For stories that change UI, verify in browser using `agent-browser` with Chrome DevTools Protocol.

**Workflow:**

```bash
agent-browser --cdp 9222 open http://localhost:3000/your-page
agent-browser --cdp 9222 snapshot -i
agent-browser --cdp 9222 click @e5
agent-browser --cdp 9222 fill @e3 "test input"
agent-browser --cdp 9222 screenshot verification.png
agent-browser --cdp 9222 get text "selector"
agent-browser --cdp 9222 is visible "selector"
```

A frontend story is NOT complete until browser verification passes.

## Stop Condition

After completing a user story, check if ALL stories have `passes: true`.

If ALL complete, reply with:
<promise>COMPLETE</promise>

If stories remain with `passes: false`, end normally (next iteration will continue).

## Important

- Work on ONE story per iteration
- Simplify code before committing
- Commit frequently
- Keep CI green
- Read Codebase Patterns in `.ralph/progress.txt` before starting
