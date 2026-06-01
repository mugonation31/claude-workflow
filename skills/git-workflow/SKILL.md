---
name: git-workflow
description: Suggests commit messages, PR descriptions, and branch names following Conventional Commits best practices. Always shows the exact command for you to run — never commits, pushes, or creates branches automatically. Use when you want a well-formatted commit message, PR description, or branch name suggestion.
---

# Git Workflow

Helps you write clean, conventional git messages. You stay in control — this skill always shows you the exact command to run and waits for you to run it yourself.

**Input:** $ARGUMENTS
- `commit` or no arguments → suggest a commit message for current changes
- `pr` → suggest a PR title and description
- `branch <description>` → suggest a branch name

---

## Current git state

!`git status --short`

!`git diff --stat HEAD`

---

## Commit Mode (`/git-workflow` or `/git-workflow commit`)

### Step 1: Understand what changed

Read the staged and unstaged changes:
- Run `git diff --staged` to see what is staged
- Run `git diff` to see what is unstaged
- If nothing is staged, tell the user which files are modified and suggest what to stage with `git add <file>` before committing — never run `git add` yourself

### Step 2: Determine the commit type

Use the [Conventional Commits](https://www.conventionalcommits.org) standard. Pick the type that best describes the change:

| Type | Use when |
|------|---------|
| `feat` | A new feature or capability |
| `fix` | A bug fix |
| `refactor` | Code restructure with no behaviour change |
| `test` | Adding or updating tests |
| `docs` | Documentation only |
| `style` | Formatting, whitespace — no logic change |
| `perf` | Performance improvement |
| `chore` | Build process, dependencies, tooling |
| `ci` | CI/CD configuration changes |

### Step 3: Determine the scope (optional)

The scope is the area of the codebase affected, in parentheses after the type. Use it when the change is clearly scoped to one area (e.g. `auth`, `api`, `ui`, `db`). Omit it if the change is broad.

Examples: `feat(auth):`, `fix(api):`, `chore:`

### Step 4: Write the subject line

- Use imperative mood: "add", "fix", "update" — not "added", "fixes", "updating"
- Maximum 72 characters
- No capital letter at the start
- No period at the end
- Describe WHAT changed, not HOW

### Step 5: Write the body (if needed)

Include a body if the change is non-trivial or the subject line alone doesn't capture the WHY. Separate from the subject with a blank line. Explain the motivation, not the implementation.

### Step 6: Present the suggestion

Show the user:

1. The suggested commit message, formatted clearly
2. The exact command to run — do NOT run it yourself:

```
git commit -m "type(scope): subject line

Optional body explaining why."
```

If there are multiple logical groups of changes, suggest splitting into separate commits and show the `git add` commands for each group.

---

## PR Mode (`/git-workflow pr`)

### Step 1: Understand the branch

Run the following to gather context:
- `git log main..HEAD --oneline` — all commits on this branch
- `git diff main...HEAD --stat` — files changed vs main

### Step 2: Write the PR title

Follow the same Conventional Commits format as a commit subject line:
- `type(scope): brief description`
- Maximum 72 characters
- Imperative mood

### Step 3: Write the PR description

Use this structure:

```markdown
## What changed
[2-4 bullet points describing the changes]

## Why
[1-2 sentences on the motivation — the problem being solved or the feature being added]

## How to test
[Bulleted checklist of steps to verify the change works correctly]

## Notes
[Optional: anything reviewers should pay special attention to, known limitations, or follow-up work]
```

### Step 4: Present the suggestion

Show the user the PR title and body clearly formatted, then show the exact `gh` command to create the PR — do NOT run it yourself:

```
gh pr create --title "type(scope): description" --body "..."
```

---

## Branch Mode (`/git-workflow branch <description>`)

### Step 1: Determine the branch type

- New feature → `feature/`
- Bug fix → `fix/`
- Refactor → `refactor/`
- Documentation → `docs/`
- Chore/tooling → `chore/`

### Step 2: Write the branch name

- Lowercase, hyphen-separated
- Short but descriptive — 3 to 5 words maximum
- No special characters except hyphens

Examples:
- `feature/password-reset-flow`
- `fix/login-token-expiry`
- `refactor/auth-middleware`

### Step 3: Present the suggestion

Show the exact command to create and switch to the branch — do NOT run it yourself:

```
git checkout -b feature/your-branch-name
```

---

## Rules

1. **Never run `git commit`, `git push`, `git add`, or `git checkout -b`** — always show the command and let the user run it.
2. **Always explain the type choice** — tell the user why you picked `feat` vs `fix` vs `refactor` so they can override it if they disagree.
3. **If changes span multiple concerns**, suggest splitting into separate commits rather than cramming everything into one.
4. **If nothing is staged**, don't suggest a commit message — first help the user understand what to stage and show the `git add` commands.
