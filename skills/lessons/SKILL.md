---
name: lessons
description: Captures and stores lessons learned from the current session. Writes project-specific lessons to .claude/lessons.md and broadly applicable lessons to ~/.claude/lessons.md. Use after fixing a bug, finishing a feature, or at the end of a dev cycle. Review past lessons with /lessons show or /lessons show global.
---

# Lessons

Captures what went wrong, why, and what to do differently — so the same mistakes don't happen twice. Writes to two places: a project-specific file for codebase-specific knowledge, and a global file for principles that apply anywhere.

**Input:** $ARGUMENTS (optional)
- No arguments → capture mode: extract and store lessons from this session
- `show` → display all lessons for this project
- `show global` → display all global lessons

---

## Capture Mode

### Step 1: Gather session context

Collect context to inform lesson extraction:
- Run `git log --oneline -5` to see recent commits
- Run `git diff HEAD~1 --stat` to see what files changed
- Review what was built, discussed, or fixed in this session
- Note any findings from code review, security scan, or E2E tests if they ran

### Step 2: Ask the user

Before extracting lessons, ask one open question:

> "Before I capture lessons from this session — is there anything that went wrong or surprised you that the agents wouldn't have seen? (type 'no' to skip)"

Wait for the response and include it in your analysis alongside the agent findings.

### Step 3: Extract candidate lessons

From all context gathered, identify candidate lessons. For each one, apply the relevance filter:

**Keep a lesson only if it passes ALL three criteria:**
1. **Time-saving** — would knowing this earlier have saved more than 30 minutes?
2. **Non-obvious** — could a good, experienced developer reasonably have missed this?
3. **Actionable** — is there a concrete behaviour change for next time?

Discard anything obvious, trivial, or not actionable. Fewer high-quality lessons are far better than many low-quality ones. If nothing passes the filter, say so — don't force lessons that aren't there.

### Step 4: Categorise each lesson

For each lesson that passes the filter, decide where it belongs:

- **Project lesson** — specific to this codebase, stack, framework, or team convention. Something a developer joining this project needs to know.
- **Global lesson** — a principle broad enough to apply in any project. Not a detail, but a pattern of thinking or behaviour.

A lesson can qualify for both — write it to both files if it does.

### Step 5: Write project lessons

Check if `.claude/lessons.md` exists in the project root. If not, create it with this header:

```markdown
# Project Lessons

Lessons learned in this project. Reviewed at the start of relevant sessions.

---
```

Append each project lesson in this format:

```markdown
## YYYY-MM-DD — [brief context, e.g. "user auth bug fix" or "payment flow dev-cycle"]

**What happened:** [what went wrong or what was surprising]
**Why:** [root cause — why did this happen?]
**Next time:** [concrete action to take differently]
**Tags:** [2-4 relevant tags, e.g. security, auth, database, testing]

---
```

### Step 6: Write global lessons

Check if `~/.claude/lessons.md` exists. If not, create it with this header:

```markdown
# Global Lessons

Broadly applicable lessons across all projects.

---
```

Append each global lesson in this format:

```markdown
## YYYY-MM-DD — [brief context]

**What happened:** [what went wrong or what was surprising]
**Why it's global:** [why this applies beyond this specific project]
**Next time:** [concrete action to take differently]
**Tags:** [2-4 relevant tags]

---
```

### Step 7: Report back

Tell the user:
- How many lessons were captured total
- How many went to project vs global (a lesson can count in both)
- List each lesson title briefly so they can see what was recorded
- If nothing passed the relevance filter, say so clearly and explain why

---

## Show Mode (`/lessons show`)

Read `.claude/lessons.md` from the project root and display all entries, most recent first.
If the file doesn't exist, say so and suggest running `/lessons` after the next session.

---

## Show Global Mode (`/lessons show global`)

Read `~/.claude/lessons.md` and display all entries, most recent first.
If the file doesn't exist, say so and suggest running `/lessons` after the next session.
