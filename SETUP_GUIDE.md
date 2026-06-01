# Claude Code — Personal Setup Guide

A step-by-step guide to understanding and installing this Claude Code configuration, written for someone new to Claude Code's extension system.

This guide doesn't just explain *what* each piece does — it explains *why* it was built that way. Understanding the thinking behind the setup means you can improve it, reshape it, or extend it in directions that suit your own workflow.

---

## Table of Contents

1. [What is Claude Code?](#1-what-is-claude-code)
2. [The Three Extension Types](#2-the-three-extension-types)
3. [Installing Claude Code](#3-installing-claude-code)
4. [How to Install This Setup](#4-how-to-install-this-setup)
5. [Building Your Own Extensions](#5-building-your-own-extensions)
6. [Skills Reference](#6-skills-reference)
7. [Agents Reference](#7-agents-reference)
8. [The Orchestrator Command](#8-the-orchestrator-command)
9. [Quick Usage Cheat Sheet](#9-quick-usage-cheat-sheet)

---

## 1. What is Claude Code?

Claude Code is Anthropic's official AI coding assistant that runs in your terminal. Unlike a chat window, it has direct access to your files, can run shell commands, read your codebase, write and edit code, and work across your entire project — not just whatever you paste into a box.

You run it by typing `claude` in your terminal from inside any project folder.

**Official docs:** https://code.claude.com/docs

---

## 2. The Three Extension Types

Claude Code can be extended in three ways. Think of them as layers, each building on the previous.

### Skills

A skill is a Markdown file with instructions that Claude follows when you invoke it. It's the simplest extension — just a file with a name and a description.

- **Lives at:** `~/.claude/skills/<skill-name>/SKILL.md`
- **How to invoke:** Type `/skill-name` in Claude Code, or just describe what you want and Claude will load the relevant skill automatically
- **The `description` field is important** — Claude reads it to decide when to load the skill without you asking

**Why skills instead of just typing instructions each time?**
Without skills, you'd paste the same checklist or procedure into every session. Skills load only when needed, cost nothing when idle, and stay consistent — Claude follows the same steps every time rather than improvising a different approach each session.

### Where skills live — personal vs. project

You have a choice of where to store a skill, and that choice determines which projects can use it:

| Location | Path | Available in |
|----------|------|-------------|
| **Personal (global)** | `~/.claude/skills/<skill-name>/SKILL.md` | Every project on your machine |
| **Project (local)** | `.claude/skills/<skill-name>/SKILL.md` | This project only |

**Personal skills** live in your home directory (`~/.claude/`). They follow you across every project you open — install once, use everywhere. This is where the skills in this setup live, because tools like code review and security scanning are useful in any project.

**Project skills** live inside a specific project folder, at `.claude/skills/` in the project root. Only that project can see them. Use this when a skill is specific to one codebase — for example, a skill that knows your deployment process, your specific API conventions, or your team's review checklist for that repo.

**Why does this distinction matter?**
A skill that hardcodes knowledge about one project (e.g., "run `make deploy-staging` to deploy") would be confusing or broken if it loaded in a different project. Keeping general-purpose skills personal and project-specific skills local prevents that bleed-through. It also means you can share project skills by committing the `.claude/skills/` folder to the repo, so your whole team gets them automatically.

**The skills in this setup are all personal** — they live at `~/.claude/skills/` and work across every project you open. If you want any of them to be project-only instead, move them into `.claude/skills/` inside that project.

**Example skill file** (`~/.claude/skills/my-skill/SKILL.md`):
```yaml
---
name: my-skill
description: Does X. Use when the user asks about Y or Z.
---

## Instructions

Step 1: Do this
Step 2: Then do that
```

---

### Agents (Subagents)

An agent is a specialist Claude that handles a specific type of task in its own separate context window. When you launch an agent, it runs independently from your main conversation.

- **Lives at:** `~/.claude/agents/<agent-name>.md`
- **How they're used:** Launched automatically by Claude or by the Orchestrator workflow
- **Key fields:** `name`, `description`, `tools` (what it's allowed to use), `model`, `skills` (which skills it loads)

**Why agents instead of doing everything in one conversation?**
A single conversation accumulates context fast. If you ask Claude to review code, run security scans, and write tests all in one thread, the outputs pile up and Claude can lose focus. Agents each work in their own clean context, with only the tools they need — a security scanner doesn't need write access, a planner doesn't need internet access. This keeps each specialist focused and prevents them from interfering with each other.

**Example agent file** (`~/.claude/agents/my-agent.md`):
```yaml
---
name: my-agent
description: Does X. Invoke when the user wants Y.
tools: Read, Glob, Grep, Bash
model: inherit
skills:
  - my-skill
---

You are a specialist for X.
Follow the my-skill instructions exactly.
```

---

### Commands (Slash Commands)

Commands are the older format for custom `/` triggers. They work identically to skills but without the directory structure — a single `.md` file in `.claude/commands/` creates a `/command-name` you can type.

- **Lives at:** `~/.claude/commands/<command-name>.md`
- **How to invoke:** Type `/command-name [arguments]` in Claude Code
- **`$ARGUMENTS`** — a placeholder in the file that gets replaced with whatever you type after the command name

**Why do both formats exist?**
Commands were the original extension format. Skills are the newer, recommended format — they support directories (for supporting files), frontmatter for auto-invocation, and more features. Commands still work and aren't going away, but new extensions are better written as skills. This setup uses a command for the Orchestrator because it was written before the skill format was available — it could be migrated to a skill without changing how it behaves.

> **Note:** Skills and commands have been merged in the current version of Claude Code. Both formats work. Skills are recommended going forward.

---

## 3. Installing Claude Code

### Prerequisites
- A terminal (macOS, Linux, or WSL on Windows)
- Node.js 18 or later: https://nodejs.org
- An Anthropic account: https://console.anthropic.com

### Install
```bash
npm install -g @anthropic-ai/claude-code
```

### First run
```bash
claude
```

On first run it will prompt you to log in. Follow the on-screen instructions.

### Verify it works
```bash
claude --version
```

---

## 4. How to Install This Setup

This setup contains **skills**, **agents**, and a **command** that work together. All of them are personal (not project-specific), meaning once installed they are available in every project you open with Claude Code.

### Step 1 — Create the required directories

```bash
mkdir -p ~/.claude/skills
mkdir -p ~/.claude/agents
mkdir -p ~/.claude/commands
```

### Step 2 — Copy the files

Copy the following directories and files into your home directory's `.claude` folder:

```
~/.claude/
├── skills/
│   ├── code-review/        ← copy this whole folder
│   ├── tdd-guide/          ← copy this whole folder
│   ├── security-scan/      ← copy this whole folder
│   ├── e2e-testing/        ← copy this whole folder
│   ├── planner/            ← copy this whole folder
│   ├── skill-creator/      ← copy this whole folder
│   └── agent-from-skill/   ← copy this whole folder
├── agents/
│   ├── code-reviewer.md    ← copy this file
│   ├── e2e-tester.md       ← copy this file
│   ├── planner.md          ← copy this file
│   ├── security-scanner.md ← copy this file
│   └── tdd-developer.md    ← copy this file
└── commands/
    └── orchestrator.md     ← copy this file
```

### Step 3 — Verify

Start Claude Code in any project:

```bash
claude
```

Type `/` and press Tab — you should see the available skills and commands listed, including `/code-review`, `/tdd-guide`, `/security-scan`, `/orchestrator`, and others.

---

## 5. Building Your Own Extensions

One of the strengths of this setup is that it includes tools for building more tools. You don't need to write skills, agents, or commands from scratch — Claude Code can help you build them using the skills already installed.

The recommended progression is: **skill first → agent if needed → command for orchestration**. Start with a skill because it's the simplest unit. If you need that skill to run in isolation with restricted tools, convert it to an agent. If you need to chain multiple agents together with arguments, write a command.

---

### Step 1 — Build a skill with `/skill-creator`

The fastest way to create a new skill is to describe what you want and let `/skill-creator` do the work. It knows the correct file format, how to write a `description` that triggers auto-invocation, and how to structure instructions so Claude follows them reliably.

```
/skill-creator a skill that checks database migrations for irreversible changes before running them
```

Claude will:
1. Research best practices for the task
2. Write a `SKILL.md` with proper frontmatter
3. Save it to `~/.claude/skills/<name>/SKILL.md`

The skill is immediately available — no restart needed. Test it straight away with `/skill-name` or by describing the task.

**Want to write one manually instead?**
Create the directory and file yourself, following this format:

```yaml
---
name: my-skill
description: What this skill does. Use when the user asks about X or wants to Y.
---

## Instructions

Step 1: ...
Step 2: ...
```

The `description` is the most important field — Claude reads it to decide when to load the skill automatically without you typing `/skill-name`. Write it as a sentence that describes both the task and the trigger phrases.

**Reference:** https://code.claude.com/docs/en/skills

---

### Step 2 — Convert it to an agent with `/agent-from-skill`

Once you have a working skill, you can turn it into a subagent — a specialist that runs in its own context with only the tools it needs.

```
/agent-from-skill my-skill
```

Claude will:
1. Read your skill's `SKILL.md`
2. Generate an agent file at `~/.claude/agents/<name>.md`
3. Pre-wire it to load your skill and give it a focused persona

**Want to write one manually?**
Create a `.md` file in `~/.claude/agents/` with this structure:

```yaml
---
name: my-agent
description: What this agent does and when to invoke it.
tools: Read, Glob, Grep, Bash
model: inherit
skills:
  - my-skill
---

You are a specialist for X.
Follow the my-skill instructions exactly.
```

The `tools:` field is where you enforce the principle of least privilege — only give the agent the tools it genuinely needs. Read-only agents (reviewers, scanners) should never have `Write` or `Edit`.

**Reference:** https://code.claude.com/docs/en/sub-agents

---

### Step 3 — Write a command to chain things together

Commands are best for workflows that accept arguments and orchestrate multiple agents in sequence. You write them manually — there's no generator for commands yet (though `/skill-creator` can get you close).

Create a `.md` file in `~/.claude/commands/`:

```yaml
---
name: my-workflow
description: Runs X then Y then Z. Usage: /my-workflow <description>
---

# My Workflow

**Input:** $ARGUMENTS

## Phase 1
Use the `my-agent` subagent to do X with the input above.
Pause and ask the user to confirm before continuing.

## Phase 2
Use the `another-agent` subagent to do Y based on Phase 1's output.
```

`$ARGUMENTS` is replaced with whatever the user types after the command name. Use it to pass the feature description, file path, or any other input through to the agents.

**Why write the workflow in plain Markdown?**
The instructions are read by Claude at runtime, not compiled or executed directly. This means you can adjust behaviour just by editing the file — no code to redeploy. The tradeoff is that complex branching logic (loops, conditionals) is harder to express. For simple linear workflows Markdown is fine; for complex orchestration you'd use Claude Code's Workflow scripting instead.

**Reference:** https://code.claude.com/docs/en/skills (commands are covered in the same page)

---

### Using the Claude docs while building

When building or customising extensions, the official docs are the authoritative reference. The most useful pages:

| What you're doing | Doc page |
|------------------|----------|
| Writing or editing a skill | https://code.claude.com/docs/en/skills |
| Creating or editing an agent | https://code.claude.com/docs/en/sub-agents |
| Understanding tool names for agents | https://code.claude.com/docs/en/tools |
| Writing a workflow script | https://code.claude.com/docs/en/workflows |
| All available slash commands | https://code.claude.com/docs/en/commands |

You can also ask Claude directly while inside Claude Code — it knows its own documentation and can help you write or debug a skill in the same session you're building it.

---

## 6. Skills Reference


Skills are the knowledge base. Each one loads instructions into Claude when you invoke it or when Claude detects it's relevant.

---

### `/code-review`

**What it does:** Reviews your code changes for correctness, security, design, and consistency. Uses [Conventional Comments](https://conventionalcomments.org) format so feedback is structured and actionable.

**Why Conventional Comments format?**
Free-form feedback is hard to act on — it's unclear whether a comment is blocking, optional, or just a thought. Conventional Comments prefix each finding with a type (`blocking:`, `suggestion:`, `nitpick:`) so you immediately know what must be fixed vs. what is optional. It's a widely used open standard, so it works well with code review tools and PRs too.

**When to use it:**
- Before committing or merging
- After finishing a feature
- When you want a second opinion on a change

**How to invoke:**
```
/code-review
```
or just ask:
```
Can you review my changes?
```

**What to expect:** A structured list of findings grouped by severity (blocking, non-blocking, suggestion), plus a final verdict of Approve or Request Changes.

---

### `/tdd-guide`

**What it does:** Enforces the Test-Driven Development (TDD) Red-Green-Refactor cycle. Writes failing tests first, then the minimum code to make them pass, then refactors.

**Why write the test before the code?**
Writing tests first forces you to think about the interface before the implementation. It also means every line of production code you write exists to make a specific failing test pass — nothing more. This eliminates over-engineering and gives you immediate confidence that the code works. The refactor step is safe because the tests protect you.

**When to use it:**
- Building a new feature from scratch
- Fixing a bug (reproduce it with a test first, then fix it)
- Adding test coverage before refactoring existing code

**How to invoke:**
```
/tdd-guide
```
or describe what you're building:
```
I need to add a login endpoint, let's do it test-first
```

**What to expect:** Claude will plan a list of tests, ask for your approval, then work through them one at a time in the Red-Green-Refactor cycle — never writing production code without a failing test first.

---

### `/security-scan`

**What it does:** Scans your code for exposed secrets, hardcoded credentials, and OWASP Top 10 vulnerabilities. By default scans only your uncommitted diff; can also scan the full codebase.

**Why scan the diff by default rather than the whole codebase?**
Scanning the full codebase on every run is slow and produces noise from issues you didn't introduce. Scanning only the diff keeps results fast and focused — you see exactly what the current change introduces. You can always run a full scan explicitly when you want a broader picture.

**Why mask secret values in the output?**
Showing the actual value of a found secret (e.g., an API key) in the terminal output creates a second exposure point — it could end up in logs, terminal history, or screenshots. Masking it (`AKIA****`) tells you where the problem is without making the exposure worse.

**When to use it:**
- Before pushing code
- When you suspect a secret was accidentally committed
- As part of a security review

**How to invoke:**
```
/security-scan
```
Or to scan the whole codebase:
```
/security-scan full
```

**What to expect:** A table of findings with severity (CRITICAL / HIGH / MEDIUM / LOW), file location, and remediation steps. Secret values are always masked.

---

### `/e2e-testing`

**What it does:** Auto-detects your testing framework (Playwright, Cypress, etc.) and application framework (React, Next.js, Vue, etc.), then scaffolds test infrastructure or generates test specs and page objects.

**Why Page Object Model (page objects)?**
Page objects separate the *what* (click the login button) from the *where* (the selector for that button). Without them, selectors are scattered across dozens of test files — change one element and you update dozens of files. With page objects, you update one place and all tests that use it stay working. This is the industry standard for maintainable E2E tests.

**Why auto-detect the framework?**
Playwright and Cypress have very different APIs, and Next.js apps have different routing patterns than plain React. Detecting the stack means the generated tests use the right APIs and structure from the start, rather than generating generic tests you have to adapt.

**When to use it:**
- Setting up E2E testing in a project for the first time
- Adding coverage for a new feature
- Generating Playwright or Cypress tests

**How to invoke:**
```
/e2e-testing
```
or describe what you want tested:
```
Write E2E tests for the checkout flow
```

**What to expect:** Page object files and test specs following best practices. It will ask before installing any packages. It never overwrites existing tests — only extends them.

---

### `/planner`

**What it does:** Decomposes a feature into vertical-slice tasks with size estimates, dependencies, files affected, and acceptance criteria. Tracks progress as you work.

**Why vertical slices instead of horizontal layers?**
A horizontal approach (backend first, then frontend, then tests) means you can't ship or demo anything until all layers are done. Vertical slices (each task delivers a complete, testable piece of behaviour) mean you can ship incrementally, get feedback early, and stop at any point with something working. Each task in this planner is a vertical slice.

**Why save the plan to a file?**
Claude's context window is wiped between sessions. Without a persisted plan file, you'd have to re-explain the feature from scratch every time. The plan file means Claude can always pick up where you left off.

**When to use it:**
- Planning a new feature before starting
- Checking what's left on a feature
- Breaking down a large task into steps

**How to invoke:**
```
/planner add user authentication with email and password
```
or check progress:
```
/planner status
```

**What to expect:** A structured plan with numbered tasks, each with a size label (XS/S/M/L), dependencies, and acceptance criteria. The plan is saved to a file in your project and updated as you complete tasks.

---

### `/skill-creator`

**What it does:** Creates a new Claude Code skill from a description. Researches best practices, writes the `SKILL.md` file with proper frontmatter, and outputs a complete skill directory ready to use.

**Why have a skill that creates skills?**
Writing a good skill from scratch requires knowing the frontmatter format, how descriptions are used for auto-invocation, and how to structure instructions so Claude follows them reliably. This skill encodes all of that — it's the fastest way to go from "I want to automate this procedure" to a working skill.

**When to use it:**
- You have a workflow you want to automate
- You keep giving Claude the same set of instructions
- You want to package a procedure as a reusable skill

**How to invoke:**
```
/skill-creator a skill that reviews database migrations for safety
```

**What to expect:** A complete skill directory at `~/.claude/skills/<name>/` with a properly formatted `SKILL.md` file.

---

### `/git-workflow`

**What it does:** Suggests commit messages, PR descriptions, and branch names following the [Conventional Commits](https://www.conventionalcommits.org) standard. Has three modes: `commit`, `pr`, and `branch`.

**Why Conventional Commits?**
Free-form commit messages like "fixed stuff" or "updates" are useless in git history. Conventional Commits give every message a type (`feat`, `fix`, `refactor`, etc.), an optional scope, and an imperative subject line. This makes the history readable, makes changelogs generatable, and makes it immediately clear what kind of change something was without reading the diff.

**Why does it show commands instead of running them?**
You should always review what's being committed before it's committed. Showing you the command means you see exactly what will happen, you can edit the message if you disagree with the suggestion, and nothing goes into your git history without your explicit approval. This is especially important before pushing — the skill never touches `git push`.

**When to use it:**
- After finishing a piece of work and you're ready to commit
- Before opening a PR and you want a well-structured description
- When starting a new branch and you want a clean, consistent name

**How to invoke:**
```
/git-workflow              ← suggest a commit message for current changes
/git-workflow commit       ← same as above
/git-workflow pr           ← suggest a PR title and description
/git-workflow branch add password reset flow  ← suggest a branch name
```

**What to expect:** Claude reads your diff, picks the right commit type and explains why, writes a subject line and body, then shows you the exact `git commit -m "..."` or `gh pr create` command to run yourself. It never runs git commands for you.

---

### `/lessons`

**What it does:** Captures what went wrong in a session, why it happened, and what to do differently next time. Writes project-specific lessons to `.claude/lessons.md` in the current project and broadly applicable lessons to `~/.claude/lessons.md` globally.

**Why two files?**
Some lessons are specific to a codebase — a quirk of the stack, a team convention, a framework gotcha. Others are principles that apply anywhere. Separating them means project lessons travel with the repo (and can be committed so the whole team benefits), while global lessons follow you personally across every project you ever open.

**Why a relevance filter?**
A lessons file that logs every minor thing becomes noise — Claude stops paying attention to it and so do you. Every candidate lesson must pass three criteria before it's written: it would have saved more than 30 minutes, it's non-obvious, and it's actionable. Anything that doesn't pass gets discarded.

**Why does it ask you a question before capturing?**
The agents see code, diffs, and findings — but not what happened in your head. Sometimes the real lesson is a wrong assumption you made before writing a single line. The open question at the end captures that.

**When to use it:**
- After fixing a bug
- After finishing a feature
- Automatically at the end of a dev-cycle run (Phase 6)

**How to invoke:**
```
/lessons
```
To review past lessons:
```
/lessons show
/lessons show global
```

**What to expect:** Claude asks one open question, then extracts and writes lessons that pass the relevance filter. Reports how many were captured and where they were written. If nothing passes the filter, it says so honestly.

---

### `/agent-from-skill`

**What it does:** Converts an existing skill into a subagent definition. Takes a skill name, reads the skill, and generates an agent file in `.claude/agents/` that wraps the skill.

**Why have both a skill and an agent for the same thing?**
A skill runs inline in your main conversation. An agent runs in its own isolated context with restricted tools. You want the agent version when the task is being orchestrated (e.g., inside a workflow), when it needs to be read-only, or when its output would flood your main thread. The skill is the logic; the agent is the deployment wrapper.

**When to use it:**
- You have a skill and want it to run as a dedicated specialist agent
- You want to use a skill inside an orchestrated workflow

**How to invoke:**
```
/agent-from-skill security-scan
```

**What to expect:** A new `.md` file in `~/.claude/agents/` with the agent definition pre-wired to use the named skill.

---

## 7. Agents Reference

Agents are specialist workers that handle specific tasks in their own context. They are launched automatically by Claude or by the Orchestrator. You don't usually invoke agents directly — they run behind the scenes.

| Agent | What it does | Tools it has | Why these tools? |
|-------|-------------|--------------|-----------------|
| `code-reviewer` | Reviews code changes. Read-only. | Read, Glob, Grep, Bash | No Write/Edit — a reviewer should never silently change your code |
| `e2e-tester` | Generates and runs E2E tests. | Read, Glob, Grep, Write, Edit, Bash | Needs Write/Edit to create test files and Bash to run them |
| `planner` | Plans features, tracks progress. | Read, Glob, Grep, Write, Edit | No Bash/WebFetch — planning from the codebase only, no side effects |
| `security-scanner` | Scans for secrets and vulnerabilities. Read-only. | Read, Glob, Grep, Bash | No Write/Edit — a scanner should report, never modify |
| `tdd-developer` | Implements features test-first. | Read, Glob, Grep, Write, Edit, Bash | Full access — needs to write tests, write code, and run both |
| `lessons-recorder` | Captures lessons from completed work. Writes to project and global lessons files. | Read, Write, Edit, Bash | Needs Write/Edit for lesson files and Bash for git context |
| `git-assistant` | Suggests commit messages, PR descriptions, and branch names. Never runs git commands. | Read, Bash | Read-only git access — Bash for status/diff/log, never for commit/push |

**Why restrict tools per agent?**
The principle of least privilege — each agent gets only the tools it actually needs. This prevents accidents (a reviewer accidentally editing a file), keeps agents focused, and makes it easier to trust their output. If you find an agent needs a tool it doesn't have, you can add it to the agent's `tools:` frontmatter field.

---

## 8. The Orchestrator Command

The Orchestrator is the most powerful piece of this setup. It chains all five agents together into a complete development workflow.

### What it does

The orchestrator has three workflows, each suited to a different situation:

| Workflow | When to use | Phases |
|----------|------------|--------|
| `dev-cycle` | Starting a new feature from scratch | Plan → TDD → Review → Security → E2E → Lessons |
| `continue` | Picking up the next task after a dev-cycle run | TDD → Review → Security → E2E → Lessons |
| `bug-fix` | Fixing a known bug | Reproduce → Fix → Review → Security → E2E → Lessons |

### `dev-cycle`

`/orchestrator dev-cycle <feature description>` runs a full six-phase development cycle, pausing between each phase to let you review and confirm before continuing:

```
Phase 1: Plan         → planner agent designs the feature tasks
Phase 2: TDD          → tdd-developer agent builds the first task test-first
Phase 3: Code Review  → code-reviewer agent reviews the changes
Phase 4: Security     → security-scanner agent checks for vulnerabilities
Phase 5: E2E Testing  → e2e-tester agent writes end-to-end tests
Phase 6: Lessons      → lessons-recorder agent captures what was learned
```

**Why this sequence?**
Each phase feeds the next in a deliberate order:
- You can't build without a plan (Phase 1 before 2)
- You can't review code that hasn't been written (Phase 2 before 3)
- Security and review both look at the same changes, so either can go third — security is placed after review so obvious code quality issues get caught first
- E2E tests come last because they validate the finished feature from the outside

### How to invoke

```
/orchestrator dev-cycle add a password reset flow
/orchestrator continue
/orchestrator bug-fix users can't log in after password reset
```

### What to expect

**dev-cycle:**
1. The Orchestrator announces the workflow and all six phases
2. Phase 1 (Plan): A structured task breakdown is presented. You confirm before continuing.
3. Phase 2 (TDD): The first task is implemented test-first. You confirm before continuing.
4. Phase 3 (Review): Code review findings are presented. You confirm before continuing.
5. Phase 4 (Security): Security scan results are presented. You confirm before continuing.
6. Phase 5 (E2E): End-to-end tests are generated and run.
7. Phase 6 (Lessons): The lessons-recorder asks one open question, then captures lessons to `.claude/lessons.md` and/or `~/.claude/lessons.md`.

**continue:**
Same as dev-cycle phases 2–6, but starts by reading your existing plan and picking the next unblocked task. If all tasks are already complete it tells you so and stops. Run it repeatedly until the feature is fully implemented.

**bug-fix:**
Phase 1 (Reproduce & Fix): The tdd-developer writes a failing test that proves the bug exists, then fixes it — test must come before code, no exceptions. Phases 2–5 are the same quality loop as dev-cycle. Phase 5 (E2E) focuses on regression testing — confirming the fix didn't break anything else.

### Important: the workflow is linear, not a loop

When Phase 3 (code review) or Phase 4 (security) finds issues, the Orchestrator **presents the findings and pauses** — it does not automatically send those issues back to TDD to fix them. Fixing is your responsibility before you confirm to move on.

**Why not auto-fix?**
An automatic fix-and-re-review loop would run without your oversight. If TDD fixes something incorrectly, the loop could silently introduce new problems or spin indefinitely. Keeping you in the loop at every handoff is intentional — the workflow is a guided process, not a fully autonomous one.

**The intended flow when issues are found:**
1. Review the findings presented by the Orchestrator
2. Tell Claude directly: *"fix the issue on line 42 in auth.js"*
3. Confirm to proceed once you're satisfied

**Want to change this behaviour?**
The Orchestrator is just a Markdown file at `~/.claude/commands/orchestrator.md`. You could modify it to add a fix-and-retry loop by having each phase check for blocking findings and re-invoke the TDD agent before confirming. The architecture supports it — this is a deliberate design choice, not a technical limitation.

### Why this is useful

Running these five phases manually requires switching between tools, copying context between conversations, and remembering to do each step. The Orchestrator handles the handoffs automatically — each phase feeds its output into the next — so the full quality loop happens in one session without you having to manage it.

---

## 9. Quick Usage Cheat Sheet

| Task | What to type |
|------|-------------|
| Review my uncommitted changes | `/code-review` |
| Scan for secrets before pushing | `/security-scan` |
| Build a feature test-first | `/tdd-guide` |
| Plan a feature | `/planner add <description>` |
| Check plan progress | `/planner status` |
| Write E2E tests for a feature | `/e2e-testing` |
| Start a new feature | `/orchestrator dev-cycle <description>` |
| Continue next task in a feature | `/orchestrator continue` |
| Fix a bug | `/orchestrator bug-fix <bug description>` |
| Suggest a commit message | `/git-workflow` |
| Suggest a PR title and description | `/git-workflow pr` |
| Suggest a branch name | `/git-workflow branch <description>` |
| Capture lessons after a session | `/lessons` |
| Review project lessons | `/lessons show` |
| Review global lessons | `/lessons show global` |
| Create a new skill | `/skill-creator <description>` |
| Convert a skill to an agent | `/agent-from-skill <skill-name>` |

---

## Further Reading

- Official Claude Code docs: https://code.claude.com/docs
- Skills reference: https://code.claude.com/docs/en/skills
- Subagents reference: https://code.claude.com/docs/en/sub-agents
- Commands reference: https://code.claude.com/docs/en/commands
- Agent Skills open standard: https://agentskills.io
