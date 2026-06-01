---
name: e2e-testing
description: Generates and manages E2E tests for web applications. Auto-detects the testing framework (Playwright, Cypress, WebdriverIO, TestCafe) and application framework (Angular, Next.js, React, Vue, Svelte) from the project. Scaffolds test infrastructure if missing. Creates page objects, test specs, and fixtures following industry best practices. Use when writing E2E tests, adding end-to-end coverage, or when the user says "e2e test", "end-to-end test", "playwright test", "cypress test", or "integration test".
---

# E2E Testing

Generates production-ready E2E tests by detecting the project's testing and application frameworks, then creating tests that follow industry best practices.

**Arguments:** `$ARGUMENTS` — accepts a target page/feature name, `setup` to scaffold infrastructure, or empty for guided mode.

**Tool constraints:** Use Read, Grep, Glob for analysis. Use Bash for running tests and package manager commands. Use Write/Edit for creating test files.

## Step 1: Detect Frameworks

Read `references/framework-detection.md` for the complete detection logic.

### 1a. Detect Application Framework
Scan `package.json` dependencies for framework identifiers:
- `@angular/core` → Angular
- `next` → Next.js
- `react` (without next) → React (CRA/Vite)
- `vue` → Vue
- `svelte` or `@sveltejs/kit` → Svelte
- `nuxt` → Nuxt

Note the framework version — it affects test patterns (e.g., Angular 19 standalone components vs NgModules).

### 1b. Detect Testing Framework
Scan `package.json` devDependencies and look for config files:
- `@playwright/test` + `playwright.config.ts` → Playwright
- `cypress` + `cypress.config.ts` → Cypress
- `@wdio/cli` + `wdio.conf.ts` → WebdriverIO
- `testcafe` → TestCafe

### 1c. Handle Missing Testing Framework
If no testing framework is detected, ask the user which they want to use. Recommend Playwright as the default choice due to its built-in auto-waiting, multi-browser support, and active development.

### 1d. Detect Existing Test Structure
Look for existing E2E directories, page objects, config files, and test scripts in `package.json`. Note what already exists to avoid overwriting.

## Step 2: Route the Request

Parse `$ARGUMENTS` to determine what to do:

- **`setup`**: Go to Step 3A — scaffold full E2E infrastructure
- **Feature/page name** (e.g., `dashboard`, `login flow`): Go to Step 3B — generate tests for specific target
- **No argument**: Ask the user what they want to test. Show detected frameworks and existing test coverage as context.

## Step 3A: Scaffold E2E Infrastructure

Only when `setup` is requested or no E2E infrastructure exists.

### Config File
Generate a framework-appropriate config file if one doesn't exist. Read `references/conventions.md` for templates per testing framework.

Key config decisions:
- Base URL matching the project's dev server
- Browser selection (chromium default, add webkit/firefox for CI)
- Screenshot/video on failure
- Reasonable timeouts (30s navigation, 5s assertions)

### Directory Structure
Create the standard directory layout for the detected testing framework:

```
e2e/                    # or cypress/ for Cypress projects
├── fixtures/           # Test data (JSON, factories)
├── pages/              # Page Object Models
├── specs/              # Test specifications
│   └── smoke/          # Quick sanity tests
└── utils/              # Shared helpers (auth, setup)
```

### Package Scripts
Suggest adding scripts to `package.json` (show the user, don't auto-add):
- Run tests headless
- Run tests with UI/headed mode
- Run specific test file

### Base Page Object
Create a base page object class that other pages extend:
- Navigation helpers
- Common assertions (page loaded, no console errors)
- Screenshot helper

## Step 3B: Generate Tests for a Target

### Analyze the Target
1. Find the target component/page files using Glob
2. Read the component template to understand UI elements (buttons, forms, links, navigation)
3. Read the component TypeScript to understand state, API calls, and user interactions
4. Read the routing config to understand navigation paths
5. Check for existing related tests to avoid duplication

### Create Page Object
For each page/feature, generate a page object that:
- Encapsulates all selectors in one place
- Uses the correct selector strategy for the detected frameworks (see conventions reference)
- Provides action methods (click, fill, navigate) that return the page object for chaining
- Provides assertion methods (isVisible, hasText, hasCount)
- Handles loading states and transitions

### Create Test Spec
Generate test specs that:
- Test the happy path first, then edge cases
- Group related tests in `describe`/`test.describe` blocks
- Use descriptive test names that explain the user behaviour being tested
- Set up test data in `beforeEach`/`beforeAll` appropriately
- Clean up after tests when needed
- Include accessibility checks where relevant

### Selector Priority
Use selectors in this order (most to least preferred):
1. `getByRole()` / role-based selectors — most resilient
2. `getByLabel()` / `getByPlaceholder()` — for form elements
3. `getByText()` — for buttons and links
4. `data-testid` — when semantic selectors aren't viable
5. CSS selectors — last resort, document why

If the component lacks good selectable attributes, suggest adding `data-testid` attributes and show where.

## Step 4: Run and Validate

### Run Tests
Execute the tests using the appropriate runner:
- **Playwright**: `npx playwright test <spec-file>`
- **Cypress**: `npx cypress run --spec <spec-file>`
- **WebdriverIO**: `npx wdio run --spec <spec-file>`
- **TestCafe**: `npx testcafe <browser> <spec-file>`

### Handle Failures
If tests fail:
1. Read the error output carefully
2. Distinguish between test bugs (wrong selector, timing) and app bugs (actual defects)
3. Fix test bugs by updating selectors, adding waits, or adjusting assertions
4. Report app bugs to the user with clear reproduction steps

### Report Results
Present a summary:
- Total tests: passed / failed / skipped
- Coverage: which pages/flows are now covered
- Suggestions for additional tests to improve coverage

## Step 5: Production Readiness Checks

When tests pass, verify production readiness standards:

### Accessibility
- Include at least one `axe-core` accessibility scan per page (Playwright: `@axe-core/playwright`, Cypress: `cypress-axe`)
- Check for WCAG 2.1 AA compliance
- Flag missing alt text, ARIA labels, keyboard navigation issues

### No Anti-Patterns
Verify generated tests don't contain:
- Hard-coded waits (`sleep`, `wait(5000)`) — use framework auto-waiting
- Flaky selectors (`:nth-child`, dynamic classes)
- Tests that depend on execution order
- Shared mutable state between tests
- Network calls to external services without mocking

### Test Independence
Each test must:
- Set up its own required state
- Not depend on other tests having run first
- Clean up after itself if it modifies shared state

## Rules

1. **Detect before generating.** Always scan the project before creating anything. Never assume a framework.
2. **Never overwrite existing tests.** Check for existing files before creating. Extend, don't replace.
3. **Page Object Model is mandatory.** Every test must use a page object. Never put selectors directly in test specs.
4. **No hard waits.** Use the testing framework's built-in waiting mechanisms exclusively.
5. **Selectors must be resilient.** Prefer role/label/text selectors over CSS classes or DOM structure. Document selector choices in page objects.
6. **One assertion concern per test.** Each test should verify one user behaviour. Multiple assertions are fine if they relate to the same behaviour.
7. **Ask before installing.** If a testing framework needs to be installed, confirm with the user before running `npm install`.
8. **Match project style.** Read existing test files (unit or E2E) and match the project's naming, file structure, and coding conventions.
9. **Suggest data-testid additions.** When semantic selectors aren't viable, suggest adding `data-testid` to the component and show exactly where.
10. **Always run tests.** After generating tests, execute them and fix any failures before reporting success.
