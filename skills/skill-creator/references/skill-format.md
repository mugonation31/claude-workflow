# Claude Code Skill Format Reference

Complete specification for creating Claude Code skills. This file is the single source of truth for skill structure, frontmatter fields, and naming rules.

## Table of Contents

- [Directory Structure](#directory-structure)
- [SKILL.md Format](#skillmd-format)
- [Frontmatter Fields](#frontmatter-fields)
- [Naming Rules](#naming-rules)
- [String Substitutions](#string-substitutions)
- [Dynamic Context Injection](#dynamic-context-injection)
- [Skill Locations](#skill-locations)
- [Progressive Disclosure](#progressive-disclosure)
- [Body Patterns](#body-patterns)
- [Description Writing Guide](#description-writing-guide)

---

## Directory Structure

```
skill-name/
├── SKILL.md              # Required — main instructions
├── references/           # Optional — docs loaded on demand
├── scripts/              # Optional — executable code
└── assets/               # Optional — templates, static files
```

The directory name MUST match the `name` field in frontmatter.

## SKILL.md Format

Two parts: YAML frontmatter + Markdown body.

```yaml
---
name: skill-name
description: What it does. When to use it.
---

# Skill Title

Markdown instructions here.
```

## Frontmatter Fields

### Required

| Field         | Constraints                                    |
|:--------------|:-----------------------------------------------|
| `name`        | Max 64 chars. Lowercase, numbers, hyphens only. No leading/trailing hyphens. No consecutive hyphens. Must match directory name. |
| `description` | Max 1024 chars. What the skill does AND when to use it. Third person. |

### Optional — Standard (Agent Skills spec)

| Field           | Description                                          |
|:----------------|:-----------------------------------------------------|
| `license`       | License name or reference to LICENSE.txt              |
| `compatibility` | Environment requirements (rare)                      |
| `metadata`      | Arbitrary key-value pairs (string → string)           |

### NOT Supported in Frontmatter

The following fields appear in some Claude Code documentation but are **rejected by the runtime validator**. Do NOT use them:

- `allowed-tools` — NOT supported. Instead, document tool constraints in the skill body (e.g., "Only use Read, Grep, Glob tools").
- `argument-hint` — NOT supported. Instead, document expected arguments in the description or body.
- `disable-model-invocation` — NOT supported. Skills are always model-invocable unless hidden via `user-invocable: false`.
- `user-invocable` — NOT supported.
- `model` — NOT supported.
- `context` — NOT supported.
- `agent` — NOT supported.
- `hooks` — NOT supported.

**Only these fields are supported:** `name`, `description`, `compatibility`, `license`, `metadata`.

### Invocation Behaviour

All skills are both user-invocable and model-invocable by default. Control invocation behaviour through instructions in the skill body, not through frontmatter fields.

## Naming Rules

- Lowercase letters, numbers, hyphens only
- Max 64 characters
- No leading or trailing hyphens
- No consecutive hyphens (`--`)
- Must not contain: "anthropic", "claude"
- Prefer gerund form: `processing-pdfs`, `analyzing-code`
- Or action form: `code-review`, `deploy-production`
- Avoid vague names: `helper`, `utils`, `tools`

## String Substitutions

Use these in the SKILL.md body to access invocation arguments:

| Variable               | Description                              |
|:-----------------------|:-----------------------------------------|
| `$ARGUMENTS`           | All arguments as a string                |
| `$ARGUMENTS[N]`        | Specific argument (0-indexed)            |
| `$0`, `$1`, `$2`      | Shorthand for `$ARGUMENTS[0]`, etc.      |
| `${CLAUDE_SESSION_ID}` | Current session ID                       |

If `$ARGUMENTS` does not appear in the body, arguments are appended as `ARGUMENTS: <value>`.

## Dynamic Context Injection

The `` !`command` `` syntax runs shell commands at load time. Output replaces the placeholder.

```markdown
## Context
- Current branch: !`git branch --show-current`
- Changed files: !`git diff --name-only`
```

Use for injecting runtime data (git state, env info, file contents) into the skill context.

## Skill Locations

| Scope      | Path                                         | Visibility              |
|:-----------|:---------------------------------------------|:------------------------|
| Project    | `.claude/skills/<name>/SKILL.md`             | This project            |
| Personal   | `~/.claude/skills/<name>/SKILL.md`           | All your projects       |
| Enterprise | Managed settings                             | All org users           |
| Plugin     | `<plugin>/skills/<name>/SKILL.md`            | Where plugin is enabled |

Priority: Enterprise > Personal > Project. Plugin skills use `plugin-name:skill-name` namespace.

## Progressive Disclosure

Three-level loading to manage context efficiently:

1. **Metadata** (~100 tokens) — `name` + `description` always in context
2. **SKILL.md body** (<5k tokens) — Loaded when skill triggers
3. **Bundled resources** (unlimited) — Loaded on demand by Claude

Keep SKILL.md under 500 lines. Move detailed content to `references/`.

Reference file guidelines:
- Keep references one level deep from SKILL.md (no nested chains)
- For files over 100 lines, include a table of contents
- Reference files from SKILL.md with clear descriptions of when to read them

## Body Patterns

### Step-Based Workflow (most common)

```markdown
## Step 1: Discovery
Gather context...

## Step 2: Route the Request
Based on arguments, decide what to do...

## Step 3: Execute
Do the work...

## Step 4: Present Output
Format and show results...

## Rules
1. Hard constraint one
2. Hard constraint two
```

### Checklist Pattern

```markdown
## Pre-flight
- [ ] Check condition A
- [ ] Verify condition B

## Execute
1. Do X
2. Do Y
3. Validate Z

## Post-flight
- [ ] Confirm result
- [ ] Clean up
```

### Conditional Workflow

```markdown
## Route
Based on the input:
- If **option A**: Go to Step 2A
- If **option B**: Go to Step 2B
- Otherwise: Ask the user

## Step 2A: Handle Option A
...

## Step 2B: Handle Option B
...
```

### Feedback Loop

```markdown
## Execute
1. Generate output
2. Run validator: `scripts/validate.sh`
3. If errors found, fix and go to step 1
4. If clean, present to user
```

## Description Writing Guide

The description is the most important field. It determines whether Claude selects the skill.

### Do

- Write in third person
- Include what the skill does: "Generates unit tests for Angular components"
- Include when to use it: "Use when writing tests, adding test coverage, or fixing test failures"
- Include trigger keywords users would naturally say
- Be specific: "Extracts text and tables from PDF files, fills forms, merges documents"

### Don't

- Use first person ("I can help you...")
- Use second person ("You can use this to...")
- Be vague: "Helps with documents"
- Omit trigger context (when to use)
- Exceed 1024 characters

### Example

```
Generates and manages database migrations for PostgreSQL using Prisma.
Use when creating new tables, modifying schemas, adding indexes, or
when the user says "migration", "schema change", or "database update".
```
