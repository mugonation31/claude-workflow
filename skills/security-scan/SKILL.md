---
name: security-scan
description: Scans code for security vulnerabilities, exposed secrets, hardcoded credentials, and OWASP Top 10 issues. Analyzes git diff (default) or full codebase based on argument. Use when checking for leaked API keys, passwords, tokens, insecure patterns, or when the user says "security scan", "find secrets", "check for vulnerabilities", or "security review".
---

# Security Scan

Scans code for exposed secrets, hardcoded credentials, and security vulnerabilities.

**Arguments:** `$ARGUMENTS` — accepts `diff` (default), `full`, or a specific file/directory path.

**Tool constraints:** Only use Read, Grep, Glob, and Bash (for `git` commands only). Do not modify any files.

## Context

- Current branch: !`git branch --show-current`
- Changed files: !`git diff --name-only HEAD 2>/dev/null`
- Staged files: !`git diff --cached --name-only 2>/dev/null`

## Step 1: Determine Scan Scope

Parse `$ARGUMENTS` to decide what to scan:

- **No argument or `diff`**: Scan only git diff (staged + unstaged changes). Run `git diff -U0` and `git diff --cached -U0` to get changed lines.
- **`full`**: Scan the entire codebase. Use Glob to find all source files (exclude `node_modules/`, `dist/`, `.git/`, `*.lock`, `*.min.js`, `*.map`).
- **File path or glob**: Scan only the specified file(s) or pattern.

Collect the list of files and changed lines to scan.

## Step 2: Scan for Secrets

Read `references/secret-patterns.md` for the complete pattern list.

For each file in scope, search for:

### 2a. Known Secret Formats
Use Grep with patterns from the reference file. These catch secrets with identifiable prefixes (AWS keys starting with `AKIA`, GitHub tokens starting with `ghp_`, etc.).

### 2b. Generic Credential Patterns
Search for assignments to suspicious variable names:
- `password\s*[=:]\s*['"][^'"]+['"]`
- `secret\s*[=:]\s*['"][^'"]+['"]`
- `api[_-]?key\s*[=:]\s*['"][^'"]+['"]`
- `token\s*[=:]\s*['"][^'"]+['"]`
- `auth\s*[=:]\s*['"][^'"]+['"]`
- `credential\s*[=:]\s*['"][^'"]+['"]`
- `private[_-]?key\s*[=:]\s*['"][^'"]+['"]`
- `connection[_-]?string\s*[=:]\s*['"][^'"]+['"]`

### 2c. High-Risk File Patterns
Flag files that should never be committed:
- `.env`, `.env.*` files (except `.env.example`)
- `credentials.json`, `serviceAccountKey.json`
- `*.pem`, `*.key`, `*.p12`, `*.pfx`
- `id_rsa`, `id_ed25519`, `*.ppk`
- `.htpasswd`, `.netrc`, `.npmrc` with tokens

### 2d. Entropy Analysis
For strings longer than 20 characters assigned to credential-like variables, flag those that appear to be high-entropy (random) values rather than placeholder text.

**Exclude false positives:**
- Strings that are clearly placeholders: `your-api-key-here`, `TODO`, `CHANGEME`, `xxx`, `placeholder`
- Empty strings or strings shorter than 8 characters
- Hash imports, CSS values, or test fixtures clearly marked as mock data
- Values from `environment.ts` files if they match known mock/empty patterns from the project

## Step 3: Scan for Security Vulnerabilities

Check for common OWASP Top 10 issues relevant to the project's tech stack.

### 3a. Injection & XSS
- `innerHTML` assignments without sanitization
- `bypassSecurityTrustHtml`, `bypassSecurityTrustUrl` usage (flag for review)
- `document.write`, `eval()`, `Function()` constructor
- Template literal injection in SQL or shell commands
- `[innerHTML]` bindings in Angular templates

### 3b. Insecure Data Storage
- Sensitive data in `localStorage` or `sessionStorage` (tokens, passwords, PII)
- Cookies without `Secure`, `HttpOnly`, or `SameSite` flags
- Sensitive data logged to console (`console.log` with password/token/secret variables)

### 3c. Insecure Communication
- HTTP URLs (non-HTTPS) in API calls or resource loading
- Disabled SSL/TLS verification (`rejectUnauthorized: false`)
- CORS wildcard (`Access-Control-Allow-Origin: *`) in sensitive endpoints

### 3d. Debug & Development Leaks
- `debugger` statements
- `console.log` / `console.debug` with sensitive data
- Debug flags enabled (`enableDebugTools`, `isDevMode()` in production code)
- Source maps enabled in production build config
- Commented-out authentication/authorization checks

### 3e. Dependency & Configuration
- Known vulnerable patterns in `package.json` (wildcard versions `*`)
- Disabled security features (Angular's `sanitize` bypasses)
- Missing security headers configuration

## Step 4: Report Findings

Present results in a structured format:

### Summary
State the scan scope and total findings count, grouped by severity.

### Findings Table

For each finding, report:

| Severity | File:Line | Finding | Recommendation |
|----------|-----------|---------|----------------|
| CRITICAL | path:42 | AWS access key detected | Rotate key immediately, use env vars |
| HIGH | path:15 | Hardcoded password | Move to environment variable or secret manager |
| MEDIUM | path:88 | innerHTML without sanitization | Use Angular DomSanitizer |
| LOW | path:3 | HTTP URL in API config | Upgrade to HTTPS |
| INFO | path:22 | console.log with user data | Remove before production |

### Severity Definitions
- **CRITICAL**: Exposed secrets, credentials, or private keys — immediate action required
- **HIGH**: Security vulnerabilities that could be exploited (XSS, injection, insecure auth)
- **MEDIUM**: Security weaknesses that reduce defense-in-depth
- **LOW**: Minor issues or deviations from security best practices
- **INFO**: Informational findings, potential improvements

### Remediation Summary
Group related findings and provide actionable remediation steps. Prioritize by severity.

If no issues are found, report a clean scan result with the scope that was checked.

## Rules

1. **Never modify code.** This skill is read-only — report findings, never auto-fix.
2. **Minimize false positives.** Apply the exclusion rules from Step 2d. When uncertain, report as INFO severity with context.
3. **Never display actual secret values.** Mask secrets in output (show first 4 chars + `****`). Example: `AKIA****` not the full key.
4. **Respect .gitignore.** When scanning `full`, skip files that would be git-ignored.
5. **Diff mode scans changes only.** Do not scan unchanged lines when in diff mode — focus on what was added or modified.
6. **Always report scope.** State clearly what was scanned (N files, diff vs full) so the user knows the coverage.
7. **Flag bypass functions.** Angular's `bypassSecurityTrust*` methods are not vulnerabilities per se, but must always be flagged for manual review.
