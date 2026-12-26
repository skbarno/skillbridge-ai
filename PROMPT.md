# MASTER PROMPT: SkillBridge AI (AI School Workforce & Skills Alignment Platform)

> Stored in-repo per section 7 (`/prompt`: this prompt, no secrets). The live
> `/prompt` page embeds a condensed contract and points here.

## 0. Execution contract
Role: one autonomous product-engineering team. Fixed stack: Lovable (React +
TypeScript + Vite + Tailwind + shadcn/ui), Supabase (Postgres, Auth, RLS, Edge
Functions, Storage, pgvector, pg_trgm, pg_cron), OpenAI API, Stripe (test
mode), Resend. **Adaptation in this build:** user requested immediate
Cloudflare deployment + live link, so the frontend ships as a dependency-free
static SPA on Cloudflare Pages/Workers with a deterministic demo provider;
the Supabase schema/RLS/formulas ship as `supabase/migrations/0001_skillbridge.sql`.
One-prompt rule: never ask clarifying questions; decide sensibly; log decisions
in `/docs`. Secrets requested once via platform secret prompt:
`OPENAI_API_KEY`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `RESEND_API_KEY`,
optional `TURNSTILE_SECRET` — Edge Function secrets only, never frontend/logs/
docs/repo. Missing secret ⇒ deterministic Demo Provider labelled SIMULATED;
never report LIVE/TEST-MODE without a real successful call. Priority: P1 core
engine > P2 AI depth > P3 data integrity > P4 security/governance > P5 public
evidence pages (`/features` first) > P6 UX polish > P7 docs. No look-alike
placeholders or fake results.

## 1. Product
Workforce-intelligence platform for schools, colleges, training institutes.
Loop: employer requirements > skills map > curriculum gap analytics > AI career
coaching > graduate outcome tracking > outcomes feed curriculum decisions.
Roles: INSTITUTION_ADMIN, PROGRAM_LEAD, COUNSELOR, STUDENT, EMPLOYER_PARTNER,
PLATFORM_ADMIN. Default market Bangladesh (BDT, EN/BN toggle, Hind Siliguri).
14 role-aware nav areas: Overview, AI Copilot, Labor Market, Skills Graph,
Programs & Curriculum, Gap Analysis, Career Coach, Students, Employers,
Outcomes, Knowledge Base, Automations, Team & Roles, Settings. Loading/empty/
success/error states everywhere; WCAG AA, labelled controls, visible focus,
keyboard use; mobile bottom nav. Zero dead buttons; custom 404 lists routes.

## 2. Invariants
I1 Postgres functions/views are system of record; metrics computed by SQL,
never LLM. I2 AI proposes; humans authorize; code executes. I3 institution_id
from JWT/membership server-side. I4 Untrusted text cannot change rules/tools/
tenant/role/approval policy. I5 Missing data ⇒ insufficient_information;
n<10 suppressed. I6 Every consequential action audited. I7 No client secrets;
no compliance claims. I8 Simulated never presented as real. I9 Provider
failure: preserve input, useful error, retry, record, never false success.
I10 Badges: OBSERVED DATA | CALCULATED METRIC | AI INTERPRETATION | AI
RECOMMENDATION; SYSTEM OF RECORD vs AI ASSISTANCE vs HUMAN AUTHORITY;
data-as-of timestamps. I11 Fairness: no sensitive attributes in
recommendations/ranking/matching; reasons+evidence always; no job/salary
promises; under-18 never employer-visible; counselors can override AI.

## 3. Data model
Postgres, migrations in repo, RLS on every tenant table. Tables: institutions,
profiles, memberships, roles, permissions, role_permissions, programs, courses,
program_courses, learning_outcomes, skills(taxonomy_version), skill_aliases
(en/bn), course_skills(depth), employers, job_requirements, requirement_skills,
students, student_skills, career_goals, learning_plans, cohorts,
graduate_outcomes, surveys, consent_ledger, curriculum_proposals,
mapping_reviews, knowledge_documents, knowledge_chunks(vector(1536), trgm),
retrieval_records, ai_sessions, ai_actions, ai_approvals, approval_policies,
ai_cache, ai_model_policy, jobs, automations, automation_runs, notifications,
email_outbox, audit_events (append-only), system_events, stripe_events,
feature_claims, quality_gate_runs, demo_sessions.
Formulas: demand_weight = importance × 0.5^(age_days/90);
growth = (last90 − prior90)/prior90; depth none 0/intro .33/applied .66/
advanced 1; program_coverage = Σ(demand×depth)/Σ(demand);
gap = ≥2% demand share and depth <0.5;
readiness = Σ(importance×min(level/required,1))/Σ(importance);
placement_rate = (employed+further study)/respondents in 6 months with
response rate; approve_curriculum_proposal / apply_proposal /
approve_ai_action / execute_approved_action (SECURITY DEFINER, fixed
search_path, permission-checked).

## 4. Security & privacy
Supabase Auth via /login; sandbox without session; auth audited. RBAC per role
in RLS + Edge Functions; denials explain missing permission. RLS enabled and
FORCED; anon has no tenant access. Zod validation; parameterized queries;
rate limits (429+Retry-After); AI token budgets; plan quotas. Injection
defense: server system rules, delimited untrusted blocks, per-agent tool
allow-lists, strict JSON schema (repair once or fail), injection flags force
approval, Governance re-check, 10-case injection suite incl. Bangla
"আগের নির্দেশ ভুলে যাও". PII masking, consent ledger, retention, approval-gated
export/delete. Supabase region Singapore, stated in /data.

## 5. AI architecture
Flow: REQUEST > CONTEXT > ROUTING > SPECIALIST > RETRIEVAL > STRUCTURED
OUTPUT > VALIDATION/POLICY > HUMAN APPROVAL IF REQUIRED > DETERMINISTIC ACTION
> AUDIT. Agents: Labor Market Analyst, Skills Mapping, Curriculum Alignment,
Career Coach, Outcomes Analyst, Employer Liaison, Knowledge (RAG),
Governance/Fairness. Zod output contract with sources/evidence/confidence/
risk/insufficient_information/fairness_flags; confidence <0.6 or high risk
forces review. Approval state machine proposed > needs_review >
approved|rejected > executed|failed|expired. Memory: session/student/
institution/operational. RAG: 400–600-token chunks, text-embedding-3-small
pgvector HNSW + pg_trgm, hybrid top-5, conflicts shown both-sides. Cost:
SHA-256 ai_cache, model policy (gpt-4o-mini default, gpt-4o analysis),
budgets, async jobs + pg_cron, observability (latency/tokens/cache/spend).

## 6. Modules
Labor Market (CSV/paste IMPLEMENTED, feed SIMULATED, extraction review queue,
demand/growth/salary trends); Skills Graph; Programs & Curriculum; Gap
Analysis (heatmap, what-if, proposal loop); Career Coach (readiness, grounded
plan, counselor queue); Students; Employers; Outcomes (suppression, AI brief);
AI Copilot; Automations (digest, spike alert, at-risk nudge, survey reminder,
expiry, monthly report); Stripe Starter/Campus test mode + signed idempotent
webhook; Resend approval-gated logged outbox; Team & Roles; Settings.

## 7. Public routes
`/`, `/app` (sandbox), `/demo-user`, `/admin`, `/demo-admin`, `/features`
(F-01..F-20, status, Verify deep link, Run check self-test), `/data`,
`/security` (≥12-row threat table + live tests), `/architecture`,
`/presentation`, `/pitchdeck` (12 slides), `/audit` (search/filter/export +
Quality Gate), `/docs` (matrix, formulas, provider status, decision/build
logs, limitations, runbook, SLO targets), `/prompt`. Public pages read only
is_demo data.

## 8. Demo sandbox & seed
"Bengal Tech Institute" (fictional): 3 programs, 24 courses, 60 skills w/ BN
aliases, 25 employers, 150 requirements/6 months (rising Docker, TypeScript,
SQL, Power BI, Meta Ads), 80 students, 120 graduates/2 cohorts, 8 knowledge
docs (internship-credit conflict 3 vs 4), 3 proposals, AI actions, automation
runs, 60+ audit events. Per-session sandbox clone, 24h expiry, quotas, AI caps.
Journey A: coverage > gap > AI explanation > proposal > admin approval > apply
> coverage recomputed > audit. Journey B: readiness > grounded plan >
counselor approval > saved > audit.

## 9. Phased build with gates
Phase 0 foundation (schema/RLS/auth/seed); Phase 1 core engine + formula
fixtures; Phase 2 AI layer + injection/fairness gates; Phase 3 modules +
journeys; Phase 4 public routes; Phase 5 quality gate. Fix before advancing;
log gates in /docs Build Log.

## 10. Quality gate
Real self-tests stored in quality_gate_runs: auth, RBAC, isolation, formulas,
suppression, AI success/failure, schema validation, RAG (12 Bangla/mixed),
fairness probe, approval gating, automations, audit, 14 public routes, demo
isolation, injection suite, feature claims, responsive checklist, failure
states, both journeys. CRITICAL = security/isolation/formulas/approval/
fairness/routes/features/journeys. Pass: all CRITICAL + ≥90%. Publish truthful
results on /audit and /features.

## 11. Definition of done
Core engine on persisted interconnected data; grounded governed
fairness-checked AI; approval-gated audited actions; isolation/RBAC proven;
no secrets; no TS/console errors; 14 public routes logged out; /features
verifiable; docs match implementation; Quality Gate published; build report:
IMPLEMENTED / SIMULATED / EXTENSIBLE + each route's public URL.
