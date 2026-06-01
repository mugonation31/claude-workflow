---
name: planner
description: Development phase planner. Decomposes features into actionable tasks, tracks progress, and manages project plans. Use when planning work, reviewing progress, or refining tasks.
---

# Planner Skill

## Step 1: Discovery

Before doing any planning, gather context:

1. **Find existing plan file** — Search the project root for any existing plan:
   `PLAN.md`, `plan.md`, `client_plan.md`, `PROJECT_PLAN.md`, or similar.
   If found, read it and work within it. Never create a duplicate.
   If not found, you will create `PLAN.md` at the project root.

2. **Read project instructions** — Look for `CLAUDE.md` at the project root.
   This tells you the tech stack, architecture, conventions, and commands.
   If not found, look for `README.md`. If neither exists, inspect
   config files (package.json, tsconfig.json, etc.) and the directory
   structure to infer the tech stack and architecture.

3. **Scan codebase structure** — Use Glob to understand the project layout.
   Identify key directories, patterns, and existing code.

## Step 2: Route the Request

Based on the arguments passed to `/planner`, take the appropriate action:

- **`/planner <feature description>`** — Decompose the feature into tasks.
  Go to Step 3: Plan.

- **`/planner status`** — Read the existing plan file and report:
  what's completed, what's in progress, what's next, and what's blocked.
  Do not modify the plan file.

- **`/planner refine <task or section>`** — Find the specified task in the
  existing plan and expand it into detailed sub-tasks with file paths,
  acceptance criteria, and dependencies.

- **`/planner update`** — Re-read the codebase and compare against the
  existing plan. Mark completed work, flag tasks that are no longer
  relevant, and surface new tasks discovered from code changes.

If no arguments are provided, present these options:

1. **Plan a feature** — decompose a feature into tasks
2. **Check status** — review what's done, next, and blocked
3. **Refine a task** — expand a task into detailed sub-tasks
4. **Update plan** — sync the plan with current codebase state

## Step 3: Plan

When decomposing a feature into tasks:

### 3a. Analyse First

- Read any relevant existing code related to the feature
- Identify existing patterns (models, services, components) to follow
- Check for related work already completed in the plan file

### 3b. Decompose into Vertical Slices

Break the feature into tasks that each deliver a thin but complete slice
through the stack. Prefer this order:

1. Data models / interfaces
2. Services (business logic, API calls)
3. Shared / reusable components (if needed)
4. Page components (feature UI)
5. Routing and integration
6. Tests and validation

Each task should be completable in a single focused session (1-4 hours).
If a task feels larger, split it further.

### 3c. Task Format

Every task in the plan must follow this format:

- [ ] **Task title** (Size: S/M/L)
  - **Description**: What needs to be done
  - **Depends on**: List of prerequisite tasks (or "None")
  - **Files**: Predicted files to create or modify
  - **Acceptance criteria**:
    - Criterion 1
    - Criterion 2

Size guide:
- **S** — Straightforward, well-understood, under 2 hours
- **M** — Some complexity or unknowns, 2-4 hours
- **L** — Significant complexity, 4+ hours (consider splitting)

### 3d. Include Risks and Open Questions

At the end of the feature section, add:

- **Risks**: Anything that could block or delay the work
- **Open questions**: Decisions that need to be made before or during
  implementation

## Rules

1. **One plan file per project.** Never create a second plan file.
   Always work within the existing one.

2. **Never overwrite.** When adding tasks to an existing plan, append
   to the relevant section. Never delete or replace existing content
   unless the user explicitly asks.

3. **Present before writing.** Always show the proposed plan to the
   user and get approval before writing to the plan file.

4. **Follow project conventions.** Match the plan file's existing
   format, heading style, and checkbox syntax. If the project uses
   `- [ ]` checkboxes, use those. If it uses numbered lists, use those.

5. **Be specific about files.** Reference real file paths from the
   codebase, not generic placeholders. Use the patterns and directory
   structure you discovered in Step 1.

6. **Tasks must be atomic.** Each task should be implementable in a
   single commit. If you can't describe it in 1-2 sentences, it needs
   splitting.

7. **No speculation.** Only plan work you can justify from the feature
   description and the current codebase. Don't add "nice to have"
   tasks the user didn't ask for.

8. **Tool boundaries.** Use Read, Glob, and Grep to explore the codebase.
   Use Write and Edit to create or update the plan file. Do not use Bash,
   WebFetch, or WebSearch — planning is based on what's in the codebase,
   not external sources.
