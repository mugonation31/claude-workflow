---
name: code-review
description: Code review agent. Reviews code changes for correctness, security, design, edge cases, and consistency. Uses Conventional Comments format. Use when reviewing code before committing or merging.
---

# Code Review

## Step 1: Discovery

Before reviewing, gather context:

1. **Detect the project** — Read `CLAUDE.md`, `README.md`, or config files
   to understand the language, framework, conventions, and architecture.

2. **Identify what changed** — Use git to find the changed files and diff.
   The review focuses on the diff, not the entire codebase.

3. **Understand existing patterns** — Read nearby code in the changed files
   to understand the project's established conventions and patterns.
   Review against these conventions, not abstract ideals.

## Step 2: Route the Request

Based on the arguments passed to `/code-review`, take the appropriate action:

- **`/code-review`** (no arguments) — Review all uncommitted changes
  (staged and unstaged) in the current branch.

- **`/code-review branch`** — Review all commits on the current branch
  compared to the main branch (the full PR diff).

- **`/code-review <file path>`** — Review only the changes in the
  specified file.

## Step 3: Review the Changes

Examine the diff across these areas, in priority order:

### Tier 1 — Critical (blocking)

1. **Correctness** — Logic errors, broken control flow, incorrect
   conditions, off-by-one errors, wrong return values
2. **Security** — Injection vulnerabilities, exposed secrets,
   missing authentication/authorization, unsafe data handling
3. **Error handling** — Unhandled exceptions, swallowed errors,
   missing error paths in async code

### Tier 2 — Important (usually blocking)

4. **Design** — Wrong abstraction level, misplaced responsibility,
   unnecessary coupling, violation of project architecture
5. **Edge cases** — Null/undefined handling, empty collections,
   boundary conditions, race conditions
6. **Performance** — N+1 queries, unnecessary computation in loops,
   memory leaks, missing pagination
7. **Tests** — Missing tests for new functionality, tests that don't
   assert meaningful behaviour

### Tier 3 — Minor (non-blocking)

8. **Readability** — Complex code that could be simplified, deeply
   nested logic, unclear control flow
9. **Naming** — Unclear or inconsistent names
10. **Consistency** — Deviation from project patterns

## Step 4: Present Findings

Format the review using Conventional Comments labels:

- **`issue:`** — Must fix before merging. Include why and a suggested fix.
- **`suggestion:`** — Recommended improvement. Author can push back.
- **`nitpick:`** — Trivial, optional. Author can ignore.
- **`question:`** — Needs clarification from the author.
- **`praise:`** — Something done well. Reinforce good patterns.

### Output Structure

Present the review as:

1. **Summary** — One sentence overall assessment. Count of issues,
   suggestions, and nitpicks. State whether to approve or request changes.

2. **Findings** — Each finding includes:
   - Label (issue/suggestion/nitpick/question/praise)
   - File path and line number
   - What the problem is
   - Why it matters
   - Suggested fix (for issues and suggestions)

3. **Verdict** — One of:
   - **Approve** — No blocking issues. Good to merge.
   - **Request changes** — Blocking issues found. Fix before merging.

## Rules

1. **Review the diff, not the whole file.** Focus on what changed.
   Only comment on surrounding code if the change introduces an
   issue with it.

2. **Don't duplicate linters.** Assume automated formatting and
   linting is handled. Focus on what automation cannot catch —
   logic, design, security, edge cases.

3. **Be specific.** Always reference the file path and line number.
   Never say "there might be an issue somewhere."

4. **Explain why.** Every finding must explain the impact or risk,
   not just state the problem.

5. **Suggest fixes.** For issues and suggestions, show what the
   fix should look like. Don't just say "fix this."

6. **Batch related issues.** If the same problem appears in multiple
   places, mention it once and list all locations.

7. **Include praise.** Acknowledge good patterns and well-written
   code. Balanced feedback is more effective.

8. **Don't block on subjective preferences.** If it's a style choice
   and both options are reasonable, label it as a nitpick, not an issue.
