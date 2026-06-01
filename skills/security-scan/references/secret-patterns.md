# Secret Detection Patterns

Regex patterns for detecting known secret formats in source code. Organized by provider/category.

## Cloud Providers

| Provider | Pattern | Description |
|----------|---------|-------------|
| AWS Access Key ID | `AKIA[0-9A-Z]{16}` | Always starts with AKIA |
| AWS Secret Access Key | `(?i)aws_secret_access_key\s*[=:]\s*['"]?[A-Za-z0-9/+=]{40}['"]?` | 40-char base64 string |
| AWS MWS Key | `amzn\.mws\.[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}` | Amazon MWS auth token |
| Google API Key | `AIza[0-9A-Za-z\-_]{35}` | Starts with AIza |
| Google OAuth Token | `ya29\.[0-9A-Za-z\-_]+` | Starts with ya29. |
| Google Service Account | `"type"\s*:\s*"service_account"` | In JSON key files |
| Azure Storage Key | `(?i)DefaultEndpointsProtocol=https;AccountName=[^;]+;AccountKey=[A-Za-z0-9+/=]{88}` | Connection string |
| Azure Client Secret | `(?i)azure[_-]?client[_-]?secret\s*[=:]\s*['"][^'"]{30,}['"]` | Azure AD secret |

## Version Control & CI/CD

| Provider | Pattern | Description |
|----------|---------|-------------|
| GitHub PAT (classic) | `ghp_[0-9a-zA-Z]{36}` | Personal access token |
| GitHub PAT (fine-grained) | `github_pat_[0-9a-zA-Z_]{82}` | Fine-grained PAT |
| GitHub OAuth Token | `gho_[0-9a-zA-Z]{36}` | OAuth access token |
| GitHub App Token | `ghu_[0-9a-zA-Z]{36}` \| `ghs_[0-9a-zA-Z]{36}` | User/server tokens |
| GitHub Refresh Token | `ghr_[0-9a-zA-Z]{36}` | Refresh token |
| GitLab PAT | `glpat-[0-9a-zA-Z\-_]{20}` | GitLab personal token |
| GitLab Pipeline Token | `glptt-[0-9a-f]{40}` | Pipeline trigger |
| Bitbucket App Password | `(?i)bitbucket[_-]?(?:app[_-]?)?password\s*[=:]\s*['"][^'"]+['"]` | App password |

## Payment & Finance

| Provider | Pattern | Description |
|----------|---------|-------------|
| Stripe Secret Key | `sk_live_[0-9a-zA-Z]{24,}` | Live secret key |
| Stripe Publishable Key | `pk_live_[0-9a-zA-Z]{24,}` | Live publishable (lower risk) |
| Stripe Restricted Key | `rk_live_[0-9a-zA-Z]{24,}` | Restricted API key |
| Stripe Webhook Secret | `whsec_[0-9a-zA-Z]{24,}` | Webhook signing secret |
| PayPal Client Secret | `(?i)paypal[_-]?(?:client[_-]?)?secret\s*[=:]\s*['"][A-Za-z0-9\-_]{40,}['"]` | OAuth client secret |
| Square Access Token | `sq0atp-[0-9A-Za-z\-_]{22}` | OAuth access token |
| Square OAuth Secret | `sq0csp-[0-9A-Za-z\-_]{43}` | OAuth secret |

## Communication & Messaging

| Provider | Pattern | Description |
|----------|---------|-------------|
| Slack Bot Token | `xoxb-[0-9]{10,13}-[0-9]{10,13}-[0-9a-zA-Z]{24}` | Bot user token |
| Slack User Token | `xoxp-[0-9]{10,13}-[0-9]{10,13}-[0-9]{10,13}-[0-9a-f]{32}` | User token |
| Slack Webhook | `https://hooks\.slack\.com/services/T[A-Z0-9]{8,}/B[A-Z0-9]{8,}/[A-Za-z0-9]{24}` | Incoming webhook |
| Discord Bot Token | `[MN][A-Za-z\d]{23,}\.[\w-]{6}\.[\w-]{27,}` | Bot auth token |
| Twilio API Key | `SK[0-9a-fA-F]{32}` | Starts with SK |
| Twilio Auth Token | `(?i)twilio[_-]?auth[_-]?token\s*[=:]\s*['"][0-9a-f]{32}['"]` | 32-char hex |
| SendGrid API Key | `SG\.[0-9A-Za-z\-_]{22}\.[0-9A-Za-z\-_]{43}` | Starts with SG. |
| Mailgun API Key | `key-[0-9a-zA-Z]{32}` | Starts with key- |

## Database

| Provider | Pattern | Description |
|----------|---------|-------------|
| PostgreSQL URI | `postgres(?:ql)?://[^:]+:[^@]+@[^/]+` | URI with password |
| MySQL URI | `mysql://[^:]+:[^@]+@[^/]+` | URI with password |
| MongoDB URI | `mongodb(?:\+srv)?://[^:]+:[^@]+@[^/]+` | URI with password |
| Redis URI | `redis://[^:]*:[^@]+@[^/]+` | URI with password |
| Supabase Service Key | `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9\.[A-Za-z0-9_-]{50,}\.[A-Za-z0-9_-]{40,}` | JWT service role key |

## SaaS & APIs

| Provider | Pattern | Description |
|----------|---------|-------------|
| OpenAI API Key | `sk-[A-Za-z0-9]{20}T3BlbkFJ[A-Za-z0-9]{20}` | Legacy format |
| OpenAI Project Key | `sk-proj-[A-Za-z0-9\-_]{80,}` | Project API key |
| Anthropic API Key | `sk-ant-[A-Za-z0-9\-_]{80,}` | Claude API key |
| Firebase Web API Key | `AIza[0-9A-Za-z\-_]{35}` | Same format as Google API |
| Firebase Server Key | `AAAA[A-Za-z0-9_-]{7}:[A-Za-z0-9_-]{140}` | FCM server key |
| Algolia API Key | `(?i)algolia[_-]?(?:api[_-]?)?key\s*[=:]\s*['"][0-9a-f]{32}['"]` | Search API key |
| Mapbox Token | `pk\.[a-zA-Z0-9]{60,}` | Public access token |
| Mapbox Secret | `sk\.[a-zA-Z0-9]{60,}` | Secret access token |
| NPM Token | `npm_[A-Za-z0-9]{36}` | Automation token |
| PyPI Token | `pypi-[A-Za-z0-9\-_]{50,}` | Upload token |
| Heroku API Key | `(?i)heroku[_-]?api[_-]?key\s*[=:]\s*['"][0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}['"]` | UUID format |
| Sentry DSN | `https://[0-9a-f]{32}@[a-z0-9.]+\.sentry\.io/[0-9]+` | Error tracking DSN |

## Cryptographic Material

| Pattern | Description |
|---------|-------------|
| `-----BEGIN (?:RSA\|EC\|DSA\|OPENSSH)? ?PRIVATE KEY-----` | Private key header |
| `-----BEGIN CERTIFICATE-----` | TLS certificate (lower risk, flag as INFO) |
| `-----BEGIN PGP PRIVATE KEY BLOCK-----` | PGP private key |

## Generic High-Risk Patterns

| Pattern | Description |
|---------|-------------|
| `(?i)(?:password\|passwd\|pwd)\s*[=:]\s*['"][^'"]{8,}['"]` | Hardcoded password |
| `(?i)(?:secret\|token\|apikey\|api_key\|api-key)\s*[=:]\s*['"][^'"]{8,}['"]` | Generic secret assignment |
| `(?i)(?:access_key\|secret_key\|private_key)\s*[=:]\s*['"][^'"]{16,}['"]` | Key assignment |
| `(?i)(?:authorization\|bearer)\s*[=:]\s*['"]Bearer\s+[A-Za-z0-9\-._~+/]+=*['"]` | Hardcoded Bearer token |
| `(?i)basic\s+[A-Za-z0-9+/]{20,}={0,2}` | Hardcoded Basic auth |

## False Positive Indicators

Skip matches when:
- Value contains: `placeholder`, `example`, `changeme`, `your-`, `todo`, `xxx`, `fake`, `test`, `mock`, `dummy`, `sample`
- Value is an empty string or less than 8 characters
- File is in `node_modules/`, `dist/`, `.git/`, or vendor directories
- File is `*.test.*`, `*.spec.*`, `*.mock.*` and value is clearly test fixture data
- Variable assignment is followed by a comment indicating it's not real (e.g., `// not a real key`)
- File is `environment.ts` with empty string values (mock mode pattern in this project)
