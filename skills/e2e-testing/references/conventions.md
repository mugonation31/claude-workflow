# E2E Testing Conventions

Best practices and patterns per testing framework. Read this after detecting the project's frameworks.

## Table of Contents

- [Page Object Model](#page-object-model)
- [Selector Strategies](#selector-strategies)
- [Test Naming](#test-naming)
- [Test Structure](#test-structure)
- [Accessibility Testing](#accessibility-testing)
- [Common Anti-Patterns](#common-anti-patterns)

## Page Object Model

### Playwright POM

```typescript
// e2e/pages/base.page.ts
import { Page, Locator, expect } from '@playwright/test';

export abstract class BasePage {
  constructor(protected readonly page: Page) {}

  abstract readonly url: string;

  async navigate(): Promise<this> {
    await this.page.goto(this.url);
    await this.waitForPageLoad();
    return this;
  }

  protected abstract waitForPageLoad(): Promise<void>;

  async hasNoConsoleErrors(): Promise<void> {
    const errors: string[] = [];
    this.page.on('console', msg => {
      if (msg.type() === 'error') errors.push(msg.text());
    });
    expect(errors).toHaveLength(0);
  }
}

// e2e/pages/dashboard.page.ts
import { BasePage } from './base.page';
import { Page, Locator, expect } from '@playwright/test';

export class DashboardPage extends BasePage {
  readonly url = '/dashboard';

  // Locators — all selectors in one place
  readonly heading = this.page.getByRole('heading', { name: /dashboard/i });
  readonly studentCards = this.page.getByTestId('student-card');
  readonly addStudentButton = this.page.getByRole('button', { name: /add student/i });

  constructor(page: Page) {
    super(page);
  }

  protected async waitForPageLoad(): Promise<void> {
    await this.heading.waitFor({ state: 'visible' });
  }

  // Actions
  async clickAddStudent(): Promise<void> {
    await this.addStudentButton.click();
  }

  // Assertions
  async expectStudentCount(count: number): Promise<void> {
    await expect(this.studentCards).toHaveCount(count);
  }
}
```

### Cypress POM

```typescript
// cypress/pages/base.page.ts
export abstract class BasePage {
  abstract readonly url: string;

  navigate(): this {
    cy.visit(this.url);
    this.waitForPageLoad();
    return this;
  }

  protected abstract waitForPageLoad(): void;
}

// cypress/pages/dashboard.page.ts
import { BasePage } from './base.page';

export class DashboardPage extends BasePage {
  readonly url = '/dashboard';

  // Selectors
  get heading() { return cy.findByRole('heading', { name: /dashboard/i }); }
  get studentCards() { return cy.findAllByTestId('student-card'); }
  get addStudentButton() { return cy.findByRole('button', { name: /add student/i }); }

  protected waitForPageLoad(): void {
    this.heading.should('be.visible');
  }

  clickAddStudent(): void {
    this.addStudentButton.click();
  }

  expectStudentCount(count: number): void {
    this.studentCards.should('have.length', count);
  }
}
```

## Selector Strategies

### Priority Order (all frameworks)

1. **Role selectors** — Most resilient, tied to accessibility semantics
   - Playwright: `page.getByRole('button', { name: 'Submit' })`
   - Cypress: `cy.findByRole('button', { name: 'Submit' })`

2. **Label selectors** — For form elements
   - Playwright: `page.getByLabel('Email address')`
   - Cypress: `cy.findByLabelText('Email address')`

3. **Placeholder selectors** — For inputs without labels
   - Playwright: `page.getByPlaceholder('Search...')`
   - Cypress: `cy.findByPlaceholderText('Search...')`

4. **Text selectors** — For buttons, links, headings
   - Playwright: `page.getByText('Sign in')`
   - Cypress: `cy.findByText('Sign in')`

5. **Test ID selectors** — When semantic selectors aren't viable
   - Playwright: `page.getByTestId('student-card')`
   - Cypress: `cy.findByTestId('student-card')`
   - HTML: `<div data-testid="student-card">`

6. **CSS selectors** — Last resort
   - Document why semantic selectors don't work
   - Avoid `.class-name` and `:nth-child()` — too brittle

### Angular-Specific Selector Notes
- Angular components create host elements — select within the component shadow DOM if using ViewEncapsulation
- `*ngIf` / `@if` elements may not be in DOM — use `waitFor` before selecting
- Router outlet content loads asynchronously — wait for navigation to complete

### Framework-Specific Selector Notes
- **Next.js**: Pages may hydrate — wait for interactive state, not just visible
- **Vue**: `v-if` elements may not be in DOM — similar to Angular `*ngIf`
- **Svelte**: Transitions may affect element visibility timing

## Test Naming

Use descriptive names that explain user behaviour, not implementation:

```typescript
// GOOD — describes user intent
test('user can create a new student profile', async ({ page }) => {});
test('dashboard shows empty state when no students exist', async ({ page }) => {});
test('form validates required fields before submission', async ({ page }) => {});

// BAD — describes implementation
test('clicking submit button calls API', async ({ page }) => {});
test('component renders correctly', async ({ page }) => {});
test('test student creation', async ({ page }) => {});
```

### File Naming

| Framework | Convention | Example |
|-----------|-----------|---------|
| Playwright | `<feature>.spec.ts` | `dashboard.spec.ts` |
| Cypress | `<feature>.cy.ts` | `dashboard.cy.ts` |
| WebdriverIO | `<feature>.e2e.ts` | `dashboard.e2e.ts` |
| TestCafe | `<feature>.test.ts` | `dashboard.test.ts` |

## Test Structure

### Arrange-Act-Assert Pattern

```typescript
test('user can add a daily summary', async ({ page }) => {
  // Arrange — navigate and set up state
  const dashboard = new DashboardPage(page);
  await dashboard.navigate();

  // Act — perform the user action
  await dashboard.clickAddSummary();
  const summaryForm = new SummaryFormPage(page);
  await summaryForm.fillDate('2024-01-15');
  await summaryForm.selectStudent('John');
  await summaryForm.submit();

  // Assert — verify the outcome
  await summaryForm.expectSuccessToast();
});
```

### Test Grouping

```typescript
test.describe('Dashboard', () => {
  test.describe('when students exist', () => {
    test.beforeEach(async ({ page }) => {
      // Set up test data
    });

    test('shows student cards', async ({ page }) => {});
    test('allows filtering by name', async ({ page }) => {});
  });

  test.describe('when no students exist', () => {
    test('shows empty state message', async ({ page }) => {});
    test('shows create student button', async ({ page }) => {});
  });
});
```

## Accessibility Testing

### Playwright + axe-core

```typescript
import AxeBuilder from '@axe-core/playwright';

test('dashboard has no accessibility violations', async ({ page }) => {
  await page.goto('/dashboard');
  const results = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa'])
    .analyze();
  expect(results.violations).toEqual([]);
});
```

### Cypress + cypress-axe

```typescript
it('dashboard has no accessibility violations', () => {
  cy.visit('/dashboard');
  cy.injectAxe();
  cy.checkA11y(null, {
    runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa'] },
  });
});
```

Include at least one accessibility scan per page in the test suite.

## Common Anti-Patterns

### Hard Waits — NEVER use these
```typescript
// BAD
await page.waitForTimeout(5000);
cy.wait(5000);

// GOOD — Playwright auto-waits on actions and assertions
await expect(page.getByText('Success')).toBeVisible();
// GOOD — Cypress auto-retries assertions
cy.findByText('Success').should('be.visible');
```

### Fragile Selectors
```typescript
// BAD — breaks when CSS changes
page.locator('.btn-primary.mt-4.mb-2');
cy.get('.card:nth-child(3) > .card-body > button');

// GOOD — resilient to styling changes
page.getByRole('button', { name: 'Save' });
cy.findByRole('button', { name: 'Save' });
```

### Test Order Dependencies
```typescript
// BAD — test B depends on test A having run
test('A: create student', async () => { /* creates student */ });
test('B: edit student', async () => { /* assumes student exists from test A */ });

// GOOD — each test sets up its own state
test('edit student', async () => {
  // Arrange: create or seed the student first
  await seedTestStudent();
  // Then test editing
});
```

### Shared Mutable State
```typescript
// BAD — tests share a variable
let studentId: string;
test('create', async () => { studentId = await createStudent(); });
test('delete', async () => { await deleteStudent(studentId); });

// GOOD — use fixtures or beforeEach
test.describe('student management', () => {
  let studentId: string;
  test.beforeEach(async () => { studentId = await seedStudent(); });
  test.afterEach(async () => { await cleanupStudent(studentId); });
});
```
