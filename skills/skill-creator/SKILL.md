---
name: skill-creator
description: Creates Claude Code skills from a description. Researches best practices, follows the official skill format, and outputs a complete skill directory. Use when creating a new skill, building a custom workflow, generating a slash command, or when the user says "create a skill", "make a skill", "build a skill", or "new skill".
---

# Skill Creator

Creates well-structured Claude Code skills by researching best practices and following the official skill specification.

## Step 1: Understand the Request

Before doing anything, clarify what the skill should do:

1. **Read the user's description** — Parse `$ARGUMENTS` for the skill's purpose, triggers, and expected behaviour.

2. **Ask targeted questions** if the description is vague. Limit to 3-5 questions max:
   - What specific task does this skill perform?
   - When should Claude trigger it automatically? (What would a user say?)
   - Should it be user-invocable, model-invocable, or both?
   - Does it need external tools (Bash, WebSearch, WebFetch) or is it read-only?
   - Are there any constraints or rules the skill must follow?

3. **Skip questions** when the description is already specific enough to proceed.

## Step 2: Research Best Practices

Search the web for domain-specific best practices related to the skill's task:

1. **Search for how experts execute this task** — Look for established workflows, industry patterns, and common pitfalls for the skill's domain.

2. **Search for relevant tooling and conventions** — Find the standard tools, libraries, or approaches professionals use for this type of work.

3. **Synthesize findings** — Extract the 3-5 most important practices that should be baked into the skill's instructions. Discard generic advice.

4. **Skip research** only if the skill is purely project-specific (e.g., a deployment script for this exact repo) where external practices don't apply.

## Step 3: Review the Skill Format

Read `references/skill-format.md` in this skill's directory. This contains the complete, up-to-date specification for Claude Code skills including frontmatter fields, naming rules, and structural requirements.

Do not rely on memory alone — always read the reference to ensure the generated skill conforms to the latest format.

## Step 4: Design the Skill

Plan the skill structure before writing:

1. **Choose the name** — Lowercase, kebab-case, max 64 chars. Prefer gerund form (`processing-pdfs`) or action form (`code-review`). Must not contain "anthropic" or "claude".

2. **Draft the description** — This is the most critical field. Write in third person. Include both what the skill does AND when to use it. Include trigger keywords that match what users would naturally say. Max 1024 chars.

3. **Frontmatter — only use supported fields:**
   - `name` — Required. Must match directory name.
   - `description` — Required. What the skill does AND when to use it.
   - `compatibility`, `license`, `metadata` — Optional, rarely needed.
   - **Do NOT use** `allowed-tools`, `argument-hint`, `disable-model-invocation`, `user-invocable`, `model`, `context`, `agent`, or `hooks` — these are rejected by the runtime validator.
   - To restrict tools, document constraints in the skill body (e.g., "Only use Read, Grep, Glob tools").
   - To document expected arguments, include them in the description or body using `$ARGUMENTS`.

4. **Plan the body structure:**
   - Step-based workflow (most common): Step 1: Discovery → Step 2: Route → Step 3: Execute → Step 4: Output
   - Checklist pattern: For multi-step procedures with validation
   - Conditional workflow: For skills with branching paths based on input

5. **Plan bundled resources** — Only if needed:
   - `references/` — Domain knowledge, schemas, API docs (loaded on demand)
   - `scripts/` — Deterministic code that shouldn't be rewritten each time
   - `assets/` — Templates, boilerplate files used in output

## Step 5: Generate the Skill

Write the skill files:

1. **Create the directory** at `.claude/skills/<skill-name>/`

2. **Write SKILL.md** following these rules:
   - Keep the body under 500 lines
   - Use imperative form in instructions ("Read the file", not "You should read the file")
   - Only include information Claude doesn't already know
   - Reference supporting files with descriptions of when to read them
   - Include a Rules section at the end with hard constraints

3. **Write supporting files** if planned in Step 4 (references, scripts, assets)

4. **Do NOT create**: README.md, CHANGELOG.md, INSTALLATION_GUIDE.md, or any auxiliary documentation

## Step 6: Present and Validate

1. **Show the generated skill** to the user with a summary:
   - Skill name and description
   - How to invoke it (`/<skill-name>` or `/<skill-name> <args>`)
   - What triggers auto-invocation (if model-invocable)
   - List of files created

2. **Validate the output:**
   - Frontmatter has `name` and `description`
   - Name matches directory name
   - Name is kebab-case, max 64 chars, no reserved words
   - Description explains what AND when, max 1024 chars
   - Body is under 500 lines
   - No deeply nested references (max one level from SKILL.md)

3. **Ask if the user wants changes** before considering the task complete.

## Rules

1. **Always research first.** Never generate a skill without checking current best practices for the domain unless the skill is purely project-specific.

2. **Always read the format reference.** Never rely on cached knowledge of the skill spec — read `references/skill-format.md` every time.

3. **Description is king.** Spend more effort on the description than any other field. It determines whether the skill triggers correctly.

4. **Conciseness over completeness.** Only include what Claude doesn't already know. A 50-token example beats a 150-token explanation.

5. **One skill, one concern.** Each skill should do one thing well. If the scope is too broad, suggest splitting into multiple skills.

6. **Match project conventions.** If creating a skill for a specific project, read CLAUDE.md and match the project's style, structure, and patterns.

7. **No auxiliary files.** Skills are for AI agents, not humans. No README, no changelog, no installation guide.

8. **Present before writing.** Always show the proposed skill structure to the user and get confirmation before writing files.
