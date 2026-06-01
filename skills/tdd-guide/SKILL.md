---
name: tdd-guide
description: Test-Driven Development guide. Enforces the Red-Green-Refactor cycle, plans test lists, writes failing tests first, then minimum implementation. Use when writing new features, fixing bugs, or adding tests.
---

# TDD Guide

## Step 1: Discovery

Before writing any tests, understand the project:

1. **Detect the tech stack** — Read `CLAUDE.md`, `README.md`, or config files
   (package.json, tsconfig.json, pyproject.toml, go.mod, Cargo.toml, etc.)
   to identify the language, framework, and test tooling.

2. **Find existing tests** — Search for test files (*.spec.ts, *.test.ts,
   *_test.go, test_*.py, etc.) to understand the project's testing
   patterns, naming conventions, and structure.

3. **Identify test configuration** — Look for test config files
   (karma.conf.js, jest.config.ts, pytest.ini, etc.) to understand
   how tests are run. If no test configuration or test files exist,
   ask the user what language and test framework they want to use
   before proceeding.

## Step 2: Route the Request

Based on the arguments passed to `/tdd-guide`, take the appropriate action:

- **`/tdd-guide <feature or task>`** — Start TDD for a new feature.
  Go to Step 3: Plan Test List.

- **`/tdd-guide bug <description>`** — Start by writing a test that
  reproduces the bug. Once it fails (RED), fix it (GREEN), then
  refactor.

- **`/tdd-guide refactor <code area>`** — Before refactoring, write
  tests that capture the current behaviour. Once covered, refactor
  while keeping all tests green.

If no arguments are provided, present these options:

1. **New feature** — TDD a new feature from scratch
2. **Bug fix** — Write a failing test that reproduces a bug, then fix it
3. **Refactor** — Add tests to existing code, then refactor safely

## Step 3: Plan Test List

Before writing any code, create an ordered list of behaviours to test.

1. **Break the feature into behaviours** — Each behaviour is one
   thing the code should do. Express it as:
   "should [expected behaviour] when [condition]"

2. **Order from simplest to most complex:**
   - Happy path first (the basic success case)
   - Edge cases second (empty inputs, boundaries)
   - Error cases last (failures, invalid data)

3. **Present the test list to the user** for approval before
   writing any test code. Example:

   ```
   Test list for: Session logging

   1. should display a log session button
   2. should open the form when button is clicked
   3. should validate required fields
   4. should call the service on valid submission
   5. should show success message after save
   6. should show error message on failure
   ```

4. **Work through the list one test at a time.** Never skip ahead.

## Step 4: Red-Green-Refactor Cycle

For each test in the list, follow this cycle strictly:

### RED — Write the failing test

1. Write one small test using the project's test patterns and conventions
2. The test must use Arrange-Act-Assert structure:
   - **Arrange** — set up preconditions
   - **Act** — perform the action
   - **Assert** — verify the outcome
3. Name the test descriptively: "should [behaviour] when [condition]"
4. Run the test. It must fail. If it passes, either the behaviour
   already exists or the test is wrong.

### GREEN — Write minimum implementation

1. Write the simplest code that makes the test pass
2. Do not add anything the test does not require
3. Hardcoding a return value is acceptable if it makes the test pass
4. Run the test. It must pass.

### REFACTOR — Clean up

1. Improve the code without changing behaviour
2. Remove duplication in both production and test code
3. Improve naming, extract methods, simplify logic
4. Run the tests after each change — they must stay green
5. Ask the user: "Tests are green. Anything to refactor before
   the next test?"

## Rules

1. **Test first, always.** Never write production code without a
   failing test. No exceptions.

2. **One test at a time.** Never write multiple failing tests at once.
   Complete one full Red-Green-Refactor cycle before starting the next.

3. **Minimum implementation.** Only write enough code to pass the
   current test. No "while I'm here" additions.

4. **Never skip refactor.** After every green test, pause and consider
   refactoring before moving on.

5. **Test behaviour, not implementation.** Tests should verify what
   the code does, not how it does it. Do not test private methods
   or internal state.

6. **Mock at boundaries only.** Mock external dependencies (databases,
   APIs, file systems). Use real collaborators for internal code
   when they are fast and deterministic.

7. **Keep tests fast.** Unit tests should run in seconds. If a test
   needs a real database or network call, it belongs in integration
   or E2E tests, not here.

8. **Match project conventions.** Use the same test patterns, file
   naming, and structure found in the project's existing tests.
