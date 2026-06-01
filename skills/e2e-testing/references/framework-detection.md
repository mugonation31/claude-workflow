# Framework Detection Guide

How to detect testing frameworks and application frameworks from project files.

## Application Framework Detection

Scan `package.json` `dependencies` (not devDependencies) for these packages:

| Package | Framework | Notes |
|---------|-----------|-------|
| `@angular/core` | Angular | Check version for standalone vs NgModule patterns |
| `next` | Next.js | App Router (v13+) vs Pages Router affects test patterns |
| `react` (without `next`) | React | Check for Vite, CRA, or Remix |
| `vue` | Vue | Check for Composition API (v3) vs Options API (v2) |
| `nuxt` | Nuxt | Vue-based SSR framework |
| `svelte` | Svelte | Check for SvelteKit (`@sveltejs/kit`) |
| `@sveltejs/kit` | SvelteKit | File-based routing |
| `gatsby` | Gatsby | React-based static site generator |
| `astro` | Astro | Multi-framework static site builder |

### Framework Version Implications

| Framework | Version Check | Impact |
|-----------|--------------|--------|
| Angular < 14 | `@angular/core` version | Uses NgModules, not standalone components |
| Angular >= 17 | `@angular/core` version | Standalone components default, new control flow |
| Next.js >= 13 | `next` version | App Router with `app/` directory |
| React >= 18 | `react` version | Concurrent features, Suspense boundaries |
| Vue 3 | `vue` version | Composition API, `<script setup>` |

## Testing Framework Detection

Check both `devDependencies` in `package.json` AND config file existence:

### Playwright

| Signal | Location |
|--------|----------|
| `@playwright/test` in devDeps | `package.json` |
| `playwright.config.ts` or `.js` | Project root or `frontend/` |
| `e2e/` or `tests/` with `.spec.ts` | Test directory |
| `npx playwright` in scripts | `package.json` scripts |

**Default directory**: `e2e/` or `tests/`
**Config template**:
```typescript
import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './e2e/specs',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: 'html',
  use: {
    baseURL: 'http://localhost:4200', // Adjust per project
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
  ],
  webServer: {
    command: 'npm start',
    url: 'http://localhost:4200', // Adjust per project
    reuseExistingServer: !process.env.CI,
  },
});
```

### Cypress

| Signal | Location |
|--------|----------|
| `cypress` in devDeps | `package.json` |
| `cypress.config.ts` or `.js` | Project root |
| `cypress/` directory | Project root |
| `npx cypress` in scripts | `package.json` scripts |

**Default directory**: `cypress/e2e/`
**Config template**:
```typescript
import { defineConfig } from 'cypress';

export default defineConfig({
  e2e: {
    baseUrl: 'http://localhost:4200',
    supportFile: 'cypress/support/e2e.ts',
    specPattern: 'cypress/e2e/**/*.cy.ts',
    viewportWidth: 1280,
    viewportHeight: 720,
    video: false,
    screenshotOnRunFailure: true,
  },
});
```

### WebdriverIO

| Signal | Location |
|--------|----------|
| `@wdio/cli` in devDeps | `package.json` |
| `wdio.conf.ts` or `.js` | Project root |
| `test/` or `e2e/` directory | Project root |

### TestCafe

| Signal | Location |
|--------|----------|
| `testcafe` in devDeps | `package.json` |
| `.testcaferc.json` or `.js` | Project root |
| `tests/` directory | Project root |

## Dev Server Detection

Detect the dev server command and port to configure `webServer` in test config:

| Framework | Typical Command | Default Port |
|-----------|----------------|-------------|
| Angular | `ng serve` / `npm start` | 4200 |
| Next.js | `next dev` / `npm run dev` | 3000 |
| React (CRA) | `react-scripts start` | 3000 |
| React (Vite) | `vite` / `npm run dev` | 5173 |
| Vue (Vite) | `vite` / `npm run dev` | 5173 |
| Nuxt | `nuxt dev` | 3000 |
| SvelteKit | `vite dev` | 5173 |

Check `package.json` scripts for the actual command and port. Look for `--port` flags or `PORT` env vars.

## Monorepo Detection

Check for monorepo indicators that affect path configuration:
- `frontend/`, `client/`, `web/`, `apps/` subdirectories
- `package.json` `workspaces` field
- `lerna.json`, `nx.json`, `turbo.json`, `pnpm-workspace.yaml`

If a monorepo, ensure test config paths are relative to the correct package root.
