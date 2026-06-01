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

A full development cycle workflow that runs five phases in sequence. Each phase produces output that feeds into the next.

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

### Unknown Workflow

If the workflow name doesn't match any known workflow, tell the user:

> Unknown workflow: `<workflow-name>`
>
> Available workflows:
> - **dev-cycle** — Plan → TDD → Review → Security → E2E

---

## Rules

1. **Always pause between phases.** Get user confirmation before moving to the next phase. The user may want to stop after any phase.
2. **Carry context forward.** Each phase should reference the output of the previous phase. Don't start fresh.
3. **Respect agent boundaries.** Delegate to each subagent as documented. Don't bypass their rules or steps.
4. **Be transparent.** At the start, announce which workflow is running and what the phases are.
