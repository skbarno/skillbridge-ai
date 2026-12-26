# Contributing to SkillBridge AI

Thanks for your interest. SkillBridge AI aligns curricula with employer
demand for schools, colleges and training institutes, starting in
Bangladesh (EN/BN). Contributions that keep the platform honest, measurable
and safe are very welcome.

## Ground rules (non-negotiable)

1. **Never commit secrets.** API keys belong in Edge Function secrets /
   platform secret prompts only — never in code, docs, issues, screenshots
   or commit messages. `.env.example` lists names only.
2. **Simulated is never presented as real.** If a provider (OpenAI, Stripe,
   Resend, Supabase, job feeds) is not actually connected, label it
   `SIMULATED` in UI and docs. Never claim a live call, charge or delivered
   email that did not happen.
3. **Metrics are computed, not generated.** Demand, coverage, gaps,
   readiness and placement come from the documented formulas/SQL — never
   from an LLM.
4. **AI proposes, humans authorize.** Consequential actions stay
   approval-gated and audited.
5. **Fairness and student protection.** Never use or infer sensitive
   attributes in recommendations or matching; under-18 students are never
   visible to employers; groups with n < 10 are suppressed.

## Getting started

No build step or install is required:

```bash
python3 -m http.server 8000 --directory dist
# or: npx serve dist
```

The whole frontend is `dist/index.html` (inline CSS/JS, no dependencies).
The production backend schema lives in
`supabase/migrations/0001_skillbridge.sql`; the specifying master prompt is
`PROMPT.md`. Deployment options are in `docs/DEPLOYMENT.md`.

## Making changes

- Keep the SPA dependency-free unless a change explicitly moves to the
  React/TypeScript/Vite target stack — discuss that in an issue first.
- Every control must work or be disabled with a reason; no dead buttons or
  broken routes. New routes must be added to the 404 route list and the
  README route table.
- New metrics need a documented formula (README + `/docs`) and, where
  applicable, the matching SQL function in a new migration — never edit an
  applied migration; add `0002_...sql`.
- Run the in-app self-tests (`/features` → Run check; report at `/audit`)
  before opening a PR, and keep the quality gate green (18/18, 12/12
  critical at time of writing). Add a self-test for new critical behaviour.
- Update the provider-status table in the README whenever a capability
  moves between IMPLEMENTED / SIMULATED / EXTENSIBLE.

## Pull requests

- One logical change per PR, with a clear description of what changed and
  how you verified it (routes checked, self-tests run, screenshots from a
  real deployment if UI changed — no mock images).
- Bangla (BN) strings: keep EN/BN parity for user-facing text where
  feasible; flag untranslated strings in the PR.

## Reporting bugs & security issues

Functional bugs: open a GitHub issue with steps to reproduce and the route.
Security vulnerabilities: do **not** open a public issue — follow
[SECURITY.md](SECURITY.md).
