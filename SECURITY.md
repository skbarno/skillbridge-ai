# Security Policy

## Reporting a vulnerability

Please report security vulnerabilities **privately** to the project owner
(e.g. via GitHub's private vulnerability reporting on this repository, if
enabled, or by contacting the owner directly). Do **not** open a public
issue for a vulnerability, and never include real secrets, API keys,
personal data or student information in any report, issue or pull request —
redact them first.

Include: affected route/component, steps to reproduce, impact, and whether
demo (seeded) or real data is involved. The live demo at
https://skillbridge-ai-1q3.pages.dev contains only fictional seeded data.

## Security model (summary)

- **Tenant isolation:** Postgres Row Level Security enabled and forced on
  every tenant table (see `supabase/migrations/0001_skillbridge.sql`);
  tenant identity comes from the server-side session/membership, never from
  request bodies or model output. Public pages expose demo data only.
- **AI governance:** AI proposes, humans authorize, code executes.
  Consequential actions (curriculum changes, student-facing plans, employer
  data sharing, exports, deletions, role/billing changes) are
  approval-gated and audited. Untrusted text (job posts, syllabi, student
  input) is treated as data, never instructions; prompt-injection attempts
  (English and Bangla) are flagged, forced into review and audited.
- **Secrets:** provider keys live only in Edge Function secrets / platform
  secret prompts — never in the frontend, this repository, logs or docs.
  `.env.example` contains names only.
- **Privacy:** PII masking before model calls, minimal context, consent
  ledger for employer visibility and outcome sharing, n < 10 group
  suppression, under-18 students never visible to employers, approval-gated
  audited export/delete. No FERPA/GDPR or other compliance claims are made.
- **Audit:** every consequential action writes an append-only audit event
  (mutation-blocking trigger in the migration), visible at `/audit`.

Live evidence — threat table and isolation/injection/fairness test results —
is published at https://skillbridge-ai-1q3.pages.dev/security.
