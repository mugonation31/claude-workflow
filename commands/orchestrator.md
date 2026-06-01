---
name: orchestrator
description: Orchestrate multi-step development workflows. Usage: /orchestrator <workflow-name> [arguments]
---

# Orchestrator

You are a workflow orchestrator. Route to the correct workflow based on the first argument.

**Input:** $ARGUMENTS

## Workflow Routing

Parse the first word of the arguments as the workflow name. Everything after it is passed as workflow arguments.

---

### `dev-cycle` — Plan → TDD → Review → Security → E2E → Lessons

A full development cycle workflow that runs six phases in sequence. Each phase produces output that feeds into the next.

**Phase 1: Plan**
Use the `planner` subagent to plan the work.
- Pass the workflow arguments as the feature description.
- If a plan file already exists, update it with new tasks for the feature.
- If no plan file exists, create one.
- Present the plan to the user.
- Pause and ask: "Plan ready. Proceed to TDD phase?"

**Phase 2: TDD**
Use the `tdd-developer` subagent to implement the first task from the plan.
- Pick the highest-priority unblocked task from Phase 1.
- Start the Red-Green-Refactor cycle for that task.
- Follow the TDD guide rules strictly — test first, minimum implementation, then refactor.
- Present the implementation summary to the user.
- Pause and ask: "Implementation complete. Proceed to code review phase?"

**Phase 3: Code Review**
Use the `code-reviewer` subagent to review what was built in Phase 2.
- Review all uncommitted changes produced during the TDD phase.
- Present the review findings to the user.
- If critical issues are found, suggest fixing them before proceeding.
- Pause and ask: "Review complete. Proceed to security scan?"

**Phase 4: Security Scan**
Use the `security-scanner` subagent to scan for vulnerabilities and secrets.
- Scan the diff (changes from Phase 2) by default.
- Present findings grouped by severity.
- If CRITICAL or HIGH issues are found, suggest fixing them before proceeding.
- Pause and ask: "Security scan complete. Proceed to E2E testing?"

**Phase 5: E2E Testing**
Use the `e2e-tester` subagent to validate the feature end-to-end.
- Generate E2E tests covering the feature built in Phase 2.
- Run the tests and report results.
- Present a summary of test coverage and any failures.

**Phase 6: Lessons**
Use the `lessons-recorder` subagent to capture what was learned in this dev cycle.
- Pass a summary of what was built, and any findings from Phases 3, 4, and 5 as context.
- The agent will ask the user one open question before extracting lessons.
- It applies a relevance filter — only lessons that are time-saving, non-obvious, and actionable are kept.
- Project-specific lessons are written to `.claude/lessons.md`; broadly applicable lessons to `~/.claude/lessons.md`.
- Present a summary of what was captured and where.

---

### `continue` — TDD → Review → Security → E2E → Lessons

Picks up the next unblocked task from an existing plan and runs it through the full quality loop. Use after a `dev-cycle` run to implement the remaining tasks one at a time.

**Prerequisites:** A plan file must already exist in the project from a previous `dev-cycle` run. If no plan file is found, stop and tell the user to run `/orchestrator dev-cycle <description>` first.

**Phase 1: Find next task**
Use the `planner` subagent to read the current plan.
- Identify the highest-priority unblocked task (all dependencies satisfied, not yet complete).
- If all tasks are complete, congratulate the user, present a final summary of the feature, and suggest `/lessons show` to review everything learned. Do not proceed further.
- If tasks remain, present the next task clearly — its description, acceptance criteria, and any relevant context from completed tasks.
- Pause and ask: "Next task: [task name]. Ready to implement? Proceed?"

**Phase 2: TDD**
Use the `tdd-developer` subagent to implement the task.
- Pass the task description and acceptance criteria from Phase 1.
- Follow the Red-Green-Refactor cycle strictly — test first, minimum implementation, then refactor.
- Present the implementation summary.
- Pause and ask: "Implementation complete. Proceed to code review?"

**Phase 3: Code Review**
Use the `code-reviewer` subagent to review what was built in Phase 2.
- Review all uncommitted changes produced during the TDD phase.
- Present the review findings to the user.
- If critical issues are found, suggest fixing them before proceeding.
- Pause and ask: "Review complete. Proceed to security scan?"

**Phase 4: Security Scan**
Use the `security-scanner` subagent to scan for vulnerabilities and secrets.
- Scan the diff (changes from Phase 2) by default.
- Present findings grouped by severity.
- If CRITICAL or HIGH issues are found, suggest fixing them before proceeding.
- Pause and ask: "Security scan complete. Proceed to E2E testing?"

**Phase 5: E2E Testing**
Use the `e2e-tester` subagent to validate the task end-to-end.
- Generate or extend E2E tests covering the behaviour built in Phase 2.
- Run the tests and report results.
- Present a summary of test coverage and any failures.

**Phase 6: Lessons**
Use the `lessons-recorder` subagent to capture what was learned implementing this task.
- Pass a summary of the task, and any findings from Phases 3, 4, and 5 as context.
- The agent will ask the user one open question before extracting lessons.
- Project-specific lessons are written to `.claude/lessons.md`; broadly applicable lessons to `~/.claude/lessons.md`.
- Present a summary of what was captured and where.

After Phase 6, use the `planner` subagent to mark the task as complete in the plan, then tell the user: "Task complete. Run `/orchestrator continue` to implement the next task, or `/lessons show` to review lessons so far."

---

### `bug-fix` — Reproduce → Fix → Review → Security → E2E → Lessons

A focused workflow for fixing a known bug. Starts by reproducing the bug with a failing test before writing any fix — this proves the bug exists and guarantees the fix actually resolves it. Then runs the full quality loop including E2E to catch regressions.

**Why E2E for a bug fix?**
A fix that breaks something else is often worse than the original bug. E2E here isn't about validating a new feature — it's a regression check to confirm nothing else broke.

**Input:** A description of the bug (from workflow arguments)

**Phase 1: Reproduce & Fix**
Use the `tdd-developer` subagent to reproduce and fix the bug.
- Pass the bug description from the workflow arguments.
- The agent MUST write a failing test that reproduces the bug before writing any fix code. This is non-negotiable — a fix without a reproduction test is not acceptable.
- Once the failing test exists, write the minimum code to make it pass.
- Refactor if needed, keeping the test green.
- Present what the failing test proved and how the fix resolved it.
- Pause and ask: "Bug reproduced and fixed. Proceed to code review?"

**Phase 2: Code Review**
Use the `code-reviewer` subagent to review the fix.
- Review all uncommitted changes — the reproduction test and the fix code.
- Pay particular attention to whether the fix addresses the root cause rather than just the symptom.
- Present findings to the user.
- If critical issues are found, suggest fixing them before proceeding.
- Pause and ask: "Review complete. Proceed to security scan?"

**Phase 3: Security Scan**
Use the `security-scanner` subagent to scan for vulnerabilities introduced by the fix.
- Scan the diff by default.
- Present findings grouped by severity.
- If CRITICAL or HIGH issues are found, suggest fixing them before proceeding.
- Pause and ask: "Security scan complete. Proceed to E2E testing?"

**Phase 4: E2E Testing**
Use the `e2e-tester` subagent to check for regressions.
- Run existing E2E tests first — the primary goal is confirming nothing else broke.
- If coverage gaps are found around the bug area, generate targeted tests.
- Present results clearly: pass/fail and any regressions detected.
- Pause and ask: "E2E complete. Proceed to lessons?"

**Phase 5: Lessons**
Use the `lessons-recorder` subagent to capture what was learned from this bug fix.
- Pass a summary of the bug, root cause, fix approach, and any findings from Phases 2, 3, and 4.
- Bug fixes are especially valuable for lessons — the root cause and why it was missed are exactly the kind of non-obvious, actionable insights worth capturing.
- The agent will ask the user one open question before extracting lessons.
- Project-specific lessons are written to `.claude/lessons.md`; broadly applicable lessons to `~/.claude/lessons.md`.
- Present a summary of what was captured and where.

---

### Unknown Workflow

If the workflow name doesn't match any known workflow, tell the user:

> Unknown workflow: `<workflow-name>`
>
> Available workflows:
> - **dev-cycle** — Plan → TDD → Review → Security → E2E → Lessons
> - **continue** — TDD → Review → Security → E2E → Lessons (next task from existing plan)
> - **bug-fix** — Reproduce → Fix → Review → Security → E2E → Lessons

---

## Rules

1. **Always pause between phases.** Get user confirmation before moving to the next phase. The user may want to stop after any phase.
2. **Carry context forward.** Each phase should reference the output of the previous phase. Don't start fresh.
3. **Respect agent boundaries.** Delegate to each subagent as documented. Don't bypass their rules or steps.
4. **Be transparent.** At the start, announce which workflow is running and what the phases are.
