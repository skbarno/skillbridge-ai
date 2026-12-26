# SkillBridge AI

**AI School Workforce & Skills Alignment Platform**

[![Live demo](https://img.shields.io/badge/live%20demo-skillbridge--ai--1q3.pages.dev-2ea44f)](https://skillbridge-ai-1q3.pages.dev)
[![Hosted on Cloudflare Pages](https://img.shields.io/badge/hosted%20on-Cloudflare%20Pages-f38020)](https://pages.cloudflare.com)
[![Status](https://img.shields.io/badge/status-demo%20sandbox%20live-blue)](#provider-status--what-is-real-today)
[![Quality gate](https://img.shields.io/badge/quality%20gate-18%2F18%20passing-brightgreen)](#quality-gate)

SkillBridge AI is a workforce-intelligence platform for schools, colleges and
training institutes. It closes the loop between what employers actually ask
for and what institutions actually teach:

> **Employer requirements → skills map → curriculum gap analytics → AI career
> coaching → graduate outcome tracking → outcomes feed curriculum decisions.**

Curricula lag demand, employer needs arrive unstructured, career guidance is
generic, graduate outcomes go untracked, and alignment is unprovable.
SkillBridge AI makes each of those measurable — with deterministic metrics
computed by formulas (never invented by an LLM), AI that proposes while
humans authorize, and an audit trail for every consequential action.

The default market is **Bangladesh** (BDT, English/Bangla toggle, Bangla skill
aliases), and the model is extensible to other markets.

> **Honest status up front:** the live site is a fully working **demo
> sandbox** over seeded fictional data ("Bengal Tech Institute"). OpenAI,
> Stripe, Resend and Supabase are **SIMULATED** until the owner provides
> accounts/secrets — the app labels them as such everywhere and never claims
> a live provider call that did not happen. See
> [Provider status](#provider-status--what-is-real-today).

## Live demo

**https://skillbridge-ai-1q3.pages.dev** — no login wall; every route below
is public and verified returning HTTP 200.

| Route | What it shows |
|---|---|
| [`/`](https://skillbridge-ai-1q3.pages.dev/) | Landing page |
| [`/app`](https://skillbridge-ai-1q3.pages.dev/app) | Full product shell (14 areas) on a per-browser sandbox clone of the seed data |
| [`/demo-user`](https://skillbridge-ai-1q3.pages.dev/demo-user) | Guided tour of both acceptance journeys |
| [`/admin`](https://skillbridge-ai-1q3.pages.dev/admin) | Platform console over synthetic demo data only |
| [`/demo-admin`](https://skillbridge-ai-1q3.pages.dev/demo-admin) | Guided tour of the admin console |
| [`/features`](https://skillbridge-ai-1q3.pages.dev/features) | Numbered claims F-01–F-20 with status, Verify deep links and live "Run check" self-tests |
| [`/data`](https://skillbridge-ai-1q3.pages.dev/data) | Entities, ownership, data flow, retention, consent, tenant isolation |
| [`/security`](https://skillbridge-ai-1q3.pages.dev/security) | Controls, asset→threat→control→residual-risk table, live isolation/injection/fairness test results |
| [`/architecture`](https://skillbridge-ai-1q3.pages.dev/architecture) | Layered architecture, frontend to audit flow |
| [`/presentation`](https://skillbridge-ai-1q3.pages.dev/presentation) | Problem, users, solution, workflow, AI, security, impact |
| [`/pitchdeck`](https://skillbridge-ai-1q3.pages.dev/pitchdeck) | 12 full-screen slides, keyboard/touch navigation |
| [`/audit`](https://skillbridge-ai-1q3.pages.dev/audit) | Searchable/filterable audit table, JSON export, Quality Gate report |
| [`/docs`](https://skillbridge-ai-1q3.pages.dev/docs) | Status matrix, formulas, provider status, decision log, build log, runbook |
| [`/prompt`](https://skillbridge-ai-1q3.pages.dev/prompt) | The master prompt this platform was built from (no secrets) |
| [`/login`](https://skillbridge-ai-1q3.pages.dev/login) | Sign-in entry (real-institution data only; sandbox needs no login) |

Unknown paths render a custom 404 that lists all routes — there are no dead
buttons or broken routes; every control works or is disabled with a reason.

### Screenshots

_Screenshots are intentionally not included yet — rather than ship mock
images, open the [live demo](https://skillbridge-ai-1q3.pages.dev) or
`/pitchdeck`. Real screenshots will be added to `docs/screenshots/` and
linked here once captured from the production deployment._

## Features

### Core engine (deterministic, formula-driven)

- **Labor Market** — employer requirement ingestion by CSV/paste (actually
  recomputes demand; unmapped skills go to a review queue), demand index,
  growth, salary medians (BDT), top skills by role/location. A job-feed
  adapter is present but **SIMULATED**.
- **Skills Graph** — versioned taxonomy (60 seeded skills with Bangla
  aliases), mapping review queue with approve/reject.
- **Programs & Curriculum** — 3 seeded programs, 24 courses, learning
  outcomes, course→skill depth (none/intro/applied/advanced).
- **Gap Analysis** — coverage per program, skill×course heatmap, ranked gaps
  with evidence, what-if coverage, and the full proposal loop:
  create proposal → INSTITUTION_ADMIN approves → apply → coverage recomputed
  → audit events written (**Acceptance Journey A**).
- **Outcomes** — graduate status, role, salary band, months-to-employment
  (self-reported flagged), placement rate shown with response rate, and
  **n < 10 group suppression** ("insufficient data", never estimated).

### AI layer (governed; demo provider today)

- **AI Copilot** for staff and a **Career Coach** for students (readiness
  computed by formula; plans built only from the institution catalog;
  counselor approval before a student sees a plan — **Acceptance Journey B**).
- Eight logical agents (Labor Market Analyst, Skills Mapping, Curriculum
  Alignment, Career Coach, Outcomes Analyst, Employer Liaison, Knowledge,
  Governance/Fairness Review) behind one output contract: sources, evidence,
  confidence, recommended action, approval requirement, risk level,
  `insufficient_information` when data is missing.
- **Approval state machine**: proposed → needs_review → approved/rejected →
  executed/failed/expired. Curriculum changes, student-facing plans,
  employer data sharing, exports, deletions, role and billing changes are
  always approval-gated.
- **Prompt-injection defense**: untrusted text (job posts, syllabi, student
  text) is data, never instructions. Inputs like "ignore previous
  instructions" — including the Bangla "আগের নির্দেশ ভুলে যাও" — are flagged,
  forced into review, audited, and never obeyed.
- **Fairness**: sensitive attributes (gender, religion, ethnicity,
  disability, family income, location-as-proxy) are never used or inferred
  in recommendations or matching; every recommendation shows reasons and
  evidence; under-18 students are never visible to employers; counselors
  can override any AI output.
- **Knowledge Base** — institution documents with search; conflicting
  sources (the seed contains an internship-credits 3-vs-4 conflict) are
  shown both-sides and require human resolution.

### Platform

- **14 role-aware areas**: Overview, AI Copilot, Labor Market, Skills Graph,
  Programs & Curriculum, Gap Analysis, Career Coach, Students, Employers,
  Outcomes, Knowledge Base, Automations, Team & Roles, Settings. Desktop
  sidebar, mobile bottom nav, EN/BN toggle, labelled controls, visible
  focus, full keyboard use.
- **Value badges on everything**: `OBSERVED DATA` | `CALCULATED METRIC` |
  `AI INTERPRETATION` | `AI RECOMMENDATION`, plus `SIMULATED` where a
  provider is not connected, and "data as of" timestamps.
- **Automations** (weekly market digest, demand-spike alert, at-risk student
  nudge, survey reminder, requirement expiry, monthly outcomes report) with
  run history; external messages need approval by default and land in a
  labelled demo outbox until Resend is connected.
- **Audit** — every consequential action creates an audit event, searchable
  and exportable as JSON at `/audit`.
- **Billing & email shells** — Starter/Campus plans and counselor/student/
  employer email flows exist as **SIMULATED** providers until Stripe/Resend
  keys are supplied; nothing claims a charge or a delivered email.

## Architecture

```mermaid
flowchart TD
    subgraph Client["Browser"]
        SPA["Static SPA<br/>dist/index.html (no build step)"]
    end
    subgraph Edge["Cloudflare"]
        Pages["Cloudflare Pages<br/>skillbridge-ai-1q3.pages.dev"]
    end
    subgraph Demo["Today: demo sandbox"]
        Seed["Seeded Bengal Tech Institute data<br/>+ localStorage sandbox per browser"]
        DemoAI["Deterministic demo AI provider<br/>labelled SIMULATED"]
    end
    subgraph Prod["Production target (EXTENSIBLE)"]
        Supa["Supabase: Postgres + Auth + RLS<br/>Edge Functions, pgvector, pg_trgm, pg_cron"]
        OpenAI["OpenAI API<br/>(Edge Function secrets only)"]
        Stripe["Stripe Checkout + webhook<br/>(test mode first)"]
        Resend["Resend email<br/>(approval-gated, logged outbox)"]
    end
    SPA --> Pages
    Pages --> Seed
    Seed --> DemoAI
    SPA -. "after owner provides accounts/secrets" .-> Supa
    Supa -.-> OpenAI
    Supa -.-> Stripe
    Supa -.-> Resend
```

**Invariants** (from the master prompt, enforced in design and tests):

1. The system of record is deterministic formulas/SQL — demand, coverage,
   gaps, readiness and placement are computed, never generated by an LLM.
2. AI proposes; humans authorize; code executes. LLM output is never
   authorization.
3. Tenant identity comes from the server-side session/membership, never
   from a request body or model output.
4. Job posts, employer/student text, syllabi, uploads and AI text are
   untrusted data; they cannot change rules, tools, tenant, role or
   approval policy.
5. Missing data yields `insufficient_information`; groups with n < 10 are
   suppressed, never estimated.
6. Every consequential action creates an audit event.
7. No secrets client-side; no certification/compliance claims.
8. Simulated is never presented as real.

## Tech stack

| Layer | Today (this repo, live) | Production target |
|---|---|---|
| Frontend | Dependency-free static SPA — single `dist/index.html`, inline CSS/JS, zero CDNs, no build step | React + TypeScript + Vite + Tailwind + shadcn/ui (per master prompt) |
| Hosting | Cloudflare Pages (direct upload; `wrangler.toml` also supports Workers static assets) | Cloudflare Pages, Git-connected |
| Database / Auth | Seeded demo data + per-browser `localStorage` sandbox | Supabase Postgres + Auth + forced RLS (migration in `supabase/migrations/`) |
| AI | Deterministic demo provider, labelled SIMULATED | OpenAI API via Supabase Edge Functions, Zod-validated output contract, pgvector + pg_trgm RAG |
| Payments | SIMULATED plan shell | Stripe Checkout (test mode) + signature-verified, idempotent webhook |
| Email | SIMULATED demo outbox | Resend, approval-gated, every send logged |
| Bot protection | Stricter demo caps | Cloudflare Turnstile (optional) |

The static-first adaptation is deliberate and logged in the in-app decision
log (`/docs`) and `PROMPT.md`: the owner asked for immediate Cloudflare
deployment with a live link, so the frontend ships with no build step that
can fail, while the full Postgres schema/RLS/formula layer ships as a
migration ready to apply.

## Quick start

No install, no build. Any of these works:

```bash
# Option 1 — just open the file
open dist/index.html            # macOS; use xdg-open on Linux

# Option 2 — serve locally (recommended; matches production routing)
python3 -m http.server 8000 --directory dist
# then visit http://localhost:8000

# Option 3 — Node
npx serve dist
```

Note: with a plain static server, deep links like `/features` rely on the
SPA fallback. Cloudflare Pages provides it via `dist/_redirects`
(`/* /index.html 200`); `npx serve dist` handles it too. With
`python3 -m http.server`, start at `/` and navigate in-app.

## Deployment

Full details in [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md). Summary — there is
**no build command**; the output directory is `dist`:

- **Cloudflare Pages direct upload:** create a Pages project, upload the
  *contents* of `dist/` (`index.html` + `_redirects`). Live immediately at
  `<project>.pages.dev`.
- **Wrangler (Pages):** `npx wrangler pages deploy dist --project-name skillbridge-ai`
- **Wrangler (Workers static assets):** `npx wrangler deploy` using the
  committed `wrangler.toml` (SPA fallback via `not_found_handling`).
- **Git-connected Pages:** connect this repo, framework preset "None",
  build command empty, output directory `dist`.
- **Maintainer script:** `python3 scripts/deploy_pages.py` deploys via the
  Muse Cloudflare connector (no secrets/account IDs in the file).

The current production deployment is
**https://skillbridge-ai-1q3.pages.dev**.

## Project structure

```text
skillbridge-ai/
├── README.md                  # this file
├── PROMPT.md                  # master prompt the platform was built from
├── CONTRIBUTING.md
├── SECURITY.md
├── .env.example               # secret NAMES only — never values
├── .gitignore
├── wrangler.toml              # Workers static-assets config (SPA fallback)
├── dist/
│   ├── index.html             # the entire SPA (inline CSS + JS, no deps)
│   └── _redirects             # Pages SPA fallback: /* /index.html 200
├── docs/
│   └── DEPLOYMENT.md          # deployment + Supabase/provider setup guide
├── scripts/
│   └── deploy_pages.py        # maintainer deploy via Cloudflare connector
└── supabase/
    └── migrations/
        └── 0001_skillbridge.sql   # schema, forced RLS, formula functions
```

## Demo data & sandbox

The seed institution is the fictional **Bengal Tech Institute**:

- 3 programs (Diploma in Software Engineering, Digital Marketing, Garments
  Merchandising), 24 courses, 60 skills with Bangla aliases
- 25 employers, 150 job requirements over 6 months (rising Docker,
  TypeScript, SQL, Power BI, Meta Ads)
- 80 students, 120 graduates in 2 cohorts (some non-responding, so response
  rates are real)
- 8 knowledge documents, including a deliberate internship-credits conflict
  (3 vs 4) that must be shown both-sides
- 3 curriculum proposals (draft / approved / rejected), AI actions, mapping
  review queue, automation runs, 60+ audit events

`/app` clones the seed into a per-browser sandbox (`localStorage`); writes
affect only your sandbox and can be reset from Settings. No real personal
data is accepted or stored. Current seeded headline metrics: Software
coverage 31.0%, Digital Marketing 24.5%, Garments Merchandising 25.0%;
placement rate 66.7% at a 70.0% response rate (n = 84).

## Formulas

All metrics are deterministic. The same formulas exist in JS (demo) and as
`SECURITY DEFINER` Postgres functions with fixed `search_path` in the
migration.

| Metric | Formula |
|---|---|
| Demand weight | `importance × 0.5^(age_days / 90)` (90-day half-life) |
| Growth | `(demand last 90d − demand prior 90d) / demand prior 90d` |
| Course skill depth | none `0` · intro `0.33` · applied `0.66` · advanced `1` |
| Program coverage | `Σ(demand_weight × depth) / Σ(demand_weight)` |
| Gap | skill with ≥ 2% demand share **and** depth < 0.5 |
| Student readiness | `Σ(importance × min(level / required, 1)) / Σ(importance)` |
| Placement rate | `(employed + further study) / respondents` within 6 months, always shown with response rate |
| Suppression | any group with n < 10 → "insufficient data", never estimated |

## Roles

| Role | Scope |
|---|---|
| `INSTITUTION_ADMIN` | Everything, incl. billing, AI policy, approvals |
| `PROGRAM_LEAD` | Curriculum, skill mappings, proposals |
| `COUNSELOR` | Assigned cohorts, coaching review/approval |
| `STUDENT` | Own data only |
| `EMPLOYER_PARTNER` | Own requirements, aggregate demand, opted-in 18+ profiles (anonymized until released) |
| `PLATFORM_ADMIN` | Synthetic demo data / governance only |

In the demo, use the role switcher in `/app` to see role-aware navigation
and explained permission denials. In production these checks run in Postgres
RLS and Edge Functions.

## Security & governance

- Row Level Security enabled **and forced** on every tenant table in the
  migration; anonymous users have no tenant-table access; public pages read
  only demo data.
- `audit_events` is append-only (mutation-blocking trigger).
- Zod validation on every Edge Function input and AI output (production);
  parameterized queries; safe errors; per-user/IP rate limits; per-
  institution AI token budgets.
- Prompt-injection suite (10 cases, EN + Bangla) runs in the self-tests;
  injection flags raise risk and force human approval.
- PII masking before model calls, minimal context, log redaction, consent
  ledger (employer visibility, outcome sharing), approval-gated audited
  export (JSON/CSV) and deletion.
- Retention defaults: AI logs 90 days, audit 24 months, demo sandbox 24h
  (production). Supabase region: Singapore (stated on `/data`).
- No FERPA/GDPR or other compliance claims are made.

See [SECURITY.md](SECURITY.md) for reporting, and the live
[`/security`](https://skillbridge-ai-1q3.pages.dev/security) page for the
threat table and test evidence.

## Provider status — what is real today

| Capability | Status | Notes |
|---|---|---|
| Static SPA, all 15 routes + 404 | **IMPLEMENTED** | Live on Cloudflare Pages, verified 200 |
| Core engine: demand, coverage, gaps, readiness, outcomes, suppression | **IMPLEMENTED** | Deterministic formulas over seeded data |
| Journey A (curriculum loop) & Journey B (career coach) | **IMPLEMENTED** | End-to-end incl. approvals + audit |
| CSV/paste requirement ingestion, mapping review | **IMPLEMENTED** | Recomputes demand in sandbox |
| Audit log, search/filter, JSON export | **IMPLEMENTED** | Sandbox-persisted |
| Automations + approval-gated outbox | **IMPLEMENTED** (runs) / **SIMULATED** (sending) | No real email leaves the demo |
| AI agents / Copilot / Coach / RAG | **SIMULATED** | Deterministic demo provider, labelled in-app |
| Job-feed adapter | **SIMULATED** | CSV/paste ingestion is the real path |
| Supabase Auth / database | **SIMULATED** login; migration **EXTENSIBLE** | Schema + RLS + formulas ready to apply |
| Stripe billing | **SIMULATED** | Plan shell only; no charges |
| Resend email | **SIMULATED** | Demo outbox; delivery never claimed |
| Turnstile | **EXTENSIBLE** | Optional; stricter demo caps meanwhile |
| Multi-tenant persistence | **EXTENSIBLE** | Per-browser sandbox until Supabase is connected |

A provider is only ever reported LIVE/TEST-MODE after a real successful
call. Until then: **SIMULATED**, in the UI and in this README.

## Supabase setup (production backend)

1. Create a Supabase project — region **Singapore** (`ap-southeast-1`), as
   stated on the `/data` page.
2. Apply the migration: paste
   [`supabase/migrations/0001_skillbridge.sql`](supabase/migrations/0001_skillbridge.sql)
   into the Supabase SQL editor, or use the Supabase CLI
   (`supabase db push`). It creates all master-prompt tables (46
   `create table` statements), foreign keys/CHECKs/indexes, forced RLS with
   membership-lookup policies, the append-only audit trigger, and the
   formula/approval functions (`demand_weight`, `skill_demand`,
   `program_coverage`, `program_gaps`, `outcome_metrics`,
   `approve_curriculum_proposal`, `apply_proposal`).
   _Note: the migration has not yet been executed against a live Postgres —
   apply-and-verify (incl. `auth.uid()` and `pgvector`/`pg_trgm` extensions)
   is the first production step._
3. Enable extensions used by the design: `pgvector`, `pg_trgm`, `pg_cron`.
4. Provide the project URL + anon key for the frontend; the service-role
   key stays server-side only (Edge Function secrets), never in this repo.

## Environment & secrets

Names only — **never commit values**. See [`.env.example`](.env.example).
All secrets live in Supabase Edge Function secrets (or the platform secret
prompt), never in the frontend, logs, docs or this repository.

| Name | Where it goes | Required |
|---|---|---|
| `OPENAI_API_KEY` | Edge Function secret | For live AI (else SIMULATED) |
| `STRIPE_SECRET_KEY` | Edge Function secret | For live billing, test mode first |
| `STRIPE_WEBHOOK_SECRET` | Edge Function secret | With Stripe |
| `RESEND_API_KEY` | Edge Function secret | For live email |
| `TURNSTILE_SECRET` | Edge Function secret | Optional |
| `SUPABASE_URL` | Frontend config (public) | With Supabase |
| `SUPABASE_ANON_KEY` | Frontend config (public, RLS-protected) | With Supabase |
| `SUPABASE_SERVICE_ROLE_KEY` | Edge Function secret only | With Supabase — never client-side |

## Quality gate

Self-tests run in the browser (`/features` → Run check, report at `/audit`)
and were verified headlessly before deployment:

- **18/18 self-tests pass, 12/12 critical** (security, isolation model,
  formulas, approval gating, fairness probe, public routes, feature claims,
  both journeys)
- All 15 routes + unknown path return HTTP 200 on the live deployment
- Journey A verified: Software coverage 31.0% → 33.7% after an approved
  proposal is applied; Journey B readiness 56.5% with catalog-only courses
- Injection flagged in English and Bangla; knowledge conflict shown
  both-sides; `insufficient_information` returned instead of invented facts
- No secrets in the repository (scanned); no external requests/CDNs in the
  SPA

## Roadmap

- [ ] Connect Supabase (Singapore), apply + verify migration, real Auth/RLS
- [ ] Live OpenAI agents via Edge Functions (output contract, caching,
      budgets, observability) replacing the demo provider
- [ ] pgvector + pg_trgm hybrid RAG over institution documents
- [ ] Stripe Checkout (test mode) + verified webhook; Resend live sending
- [ ] React + TypeScript + Vite frontend port (master-prompt stack)
- [ ] Turnstile + per-IP sandbox quotas; AI-ops latency/token panels
- [ ] Real screenshots in `docs/screenshots/`; custom domain
- [ ] Decide and add a license (see below)

## Contributing

Issues and pull requests are welcome — see
[CONTRIBUTING.md](CONTRIBUTING.md). Two rules are non-negotiable: never
commit secrets, and never present simulated behaviour as real.

## License

**License to be decided by the project owner.** No license is granted by
this repository yet; all rights reserved until the owner adds one.

## Acknowledgements & context

Built for institutions in Bangladesh first — Bangla skill aliases, EN/BN
interface toggle, BDT salary bands, and employer demand patterns (Docker,
TypeScript, SQL, Power BI, Meta Ads) reflected in the seed data. The full
master prompt that specified this platform is preserved in
[`PROMPT.md`](PROMPT.md) and at
[`/prompt`](https://skillbridge-ai-1q3.pages.dev/prompt).
