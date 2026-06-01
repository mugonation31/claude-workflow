---
name: agent-from-skill
description: Converts a Claude Code skill into a subagent. Takes a skill name as argument, reads the skill definition, and generates an agent file in .claude/agents/ following Claude Code agent conventions. Use when the user says "create agent from skill", "convert skill to agent", "make an agent from", or "agent-from-skill".
---

# Agent From Skill

Converts an existing skill into a subagent by reading the skill definition and generating a thin agent wrapper that preloads it.

**Arguments:** `$ARGUMENTS` — the skill name to convert (e.g., `security-scan`). Required.

## Step 1: Find the Skill

1. If no argument provided, list available skills from `.claude/skills/` and ask which one to convert.
2. Look for `.claude/skills/$ARGUMENTS/SKILL.md`. If not found, check `~/.claude/skills/$ARGUMENTS/SKILL.md`.
3. If still not found, report the error and list available skills.
4. Read the `SKILL.md` file — parse the frontmatter (`name`, `description`) and the body.

## Step 2: Check for Existing Agents

1. List all files in `.claude/agents/` to see what agents already exist.
2. Note existing agent names to avoid collisions in Step 3.

## Step 3: Generate Agent Name

Transform the skill name from action form to persona form:

| Skill ending | Transform | Example |
|-------------|-----------|---------|
| `-review` | `-reviewer` | `code-review` → `code-reviewer` |
| `-scan` | `-scanner` | `security-scan` → `security-scanner` |
| `-testing` | `-tester` | `e2e-testing` → `e2e-tester` |
| `-guide` | `-advisor` | `tdd-guide` → `tdd-advisor` |
| `-check` | `-checker` | `lint-check` → `lint-checker` |
| `-build` | `-builder` | `app-build` → `app-builder` |
| `-deploy` | `-deployer` | `app-deploy` → `app-deployer` |
| `-monitor` | `-monitor` | Already a persona — keep |
| `-creator` | `-creator` | Already a persona — keep |
| `-planner` | `-planner` | Already a persona — keep |
| Other | Ask user | `my-skill` → ask for a name |

If the generated name collides with an existing agent, append `-agent` (e.g., `security-scanner-agent`) or ask the user.

Show the proposed name and let the user confirm or override before proceeding.

## Step 4: Infer Agent Configuration

Read the skill body and determine:

### Tools
Scan the skill body for tool usage patterns:
- Mentions `Grep`, `search for`, `pattern match` → include `Grep`
- Mentions `Glob`, `find files`, `file pattern` → include `Glob`
- Mentions `Read`, `read the file` → include `Read`
- Mentions `Write`, `create file`, `write to` → include `Write`
- Mentions `Edit`, `modify`, `update file` → include `Edit`
- Mentions `Bash`, `git`, `npm`, `run command` → include `Bash`
- Mentions `WebSearch`, `search the web` → include `WebSearch`
- Mentions `WebFetch`, `fetch URL` → include `WebFetch`
- If the skill says "read-only" or "never modify" → exclude `Write` and `Edit`

Default to `Read, Glob, Grep, Bash` if no clear signals.

### Model
Default to `inherit`. Only suggest a specific model if the skill's complexity clearly warrants it.

### Description
Reword the skill description for agent delegation context:
- Keep the core "what it does"
- Adjust "when to use" to describe when Claude should auto-delegate
- Keep it under 1024 chars

## Step 5: Generate the Agent File

Create `.claude/agents/<agent-name>.md` following this structure:

```markdown
---
name: <agent-name>
description: <reworded description>
tools: <inferred tools>
model: inherit
skills:
  - <original-skill-name>
---

You are a <role description based on agent name>.

Follow the <skill-name> skill instructions exactly. When invoked:

1. <Key step from skill>
2. <Key step from skill>
3. <Key step from skill>

<Any constraints from the skill (read-only, masking, etc.)>
```

The agent body should be **under 25 lines**. It is a thin wrapper — all domain logic lives in the preloaded skill.

## Step 6: Confirm

Show the user:
- Agent name and file path
- Tools granted
- The skill it wraps
- How it will be triggered (auto-delegation keywords from description)

## Rules

1. **Always read the skill first.** Never generate an agent without reading the full SKILL.md.
2. **Thin agents only.** The agent file must stay under 25 lines of body content. The skill handles the logic.
3. **No duplication.** Never copy skill instructions into the agent body. Reference via `skills:` field.
4. **Check for collisions.** Always scan `.claude/agents/` before naming.
5. **Confirm the name.** Always show the proposed agent name and let the user approve or change it.
6. **Match existing conventions.** Read an existing agent in `.claude/agents/` to match the project's style before generating.
