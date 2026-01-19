---
description: Convert a PRD markdown file to .ralph/prd.json for autonomous execution
argument-hint: [path/to/prd.md]
---

# Ralph PRD Converter

Convert a markdown PRD to `.ralph/prd.json` format for Ralph's autonomous execution loop.

## Your Task

1. Read the PRD file specified by the user
2. Extract and structure user stories
3. Ensure stories are small enough for one iteration
4. Create `.ralph/prd.json`

## Output Format

```json
{
  "project": "[Project Name]",
  "branchName": "ralph/[feature-name-kebab-case]",
  "description": "[Feature description]",
  "userStories": [
    {
      "id": "US-001",
      "title": "[Story title]",
      "description": "As a [user], I want [feature] so that [benefit]",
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
```

## Story Size: THE MOST IMPORTANT RULE

**Each story must complete in ONE Ralph iteration.**

Ralph spawns a fresh AI instance per iteration with NO memory. If a story is too big, the AI runs out of context and produces broken code.

### Right-sized:
- Add a database column and migration
- Add a UI component to an existing page
- Update a server action with new logic
- Add a filter dropdown to a list

### Too big (MUST split):
- "Build the entire dashboard" → Split: schema, queries, UI components, filters
- "Add authentication" → Split: schema, middleware, login UI, session handling
- "Refactor the API" → Split: one story per endpoint

**Rule:** If you can't describe it in 2-3 sentences, split it.

## Story Ordering

Priority = dependency order. Earlier stories must NOT depend on later ones.

**Correct:**
1. Schema/database (migrations)
2. Backend logic (services, actions)
3. UI components
4. Dashboard/aggregate views

**Wrong:**
1. UI component (needs schema that doesn't exist)
2. Schema change

## Acceptance Criteria Rules

Must be VERIFIABLE, not vague.

**Good:**
- "Add `status` column with default 'pending'"
- "Filter dropdown has options: All, Active, Completed"
- "Clicking delete shows confirmation dialog"
- "Typecheck passes"

**Bad:**
- "Works correctly"
- "Good UX"
- "Handles edge cases"

**Always add to every story:**
```
"Typecheck passes"
```

**Add to UI stories:**
```
"Verify in browser using agent-browser --cdp 9222"
```

## Conversion Checklist

Before saving `.ralph/prd.json`:

- [ ] Each story completable in one iteration
- [ ] Stories ordered by dependency
- [ ] Every story has "Typecheck passes"
- [ ] UI stories have browser verification
- [ ] All criteria are verifiable
- [ ] branchName is kebab-case with `ralph/` prefix
- [ ] All stories have `passes: false`

## If .ralph/ doesn't exist

Create it:
```bash
mkdir -p .ralph
```

Then write the prd.json file.
