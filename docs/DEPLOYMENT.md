# Deployment Guide

SkillBridge AI ships as a dependency-free static SPA. There is **no build
command**; the deployable output is the `dist/` directory
(`index.html` + `_redirects`). Current production:
**https://skillbridge-ai-1q3.pages.dev** (Cloudflare Pages).

## Option 1 — Cloudflare Pages direct upload (dashboard)

1. Cloudflare dashboard → Workers & Pages → Create → Pages → Upload assets.
2. Name the project (e.g. `skillbridge-ai`).
3. Upload the **contents** of `dist/` — `index.html` and `_redirects` at the
   root of the upload (not the `dist` folder itself).
4. Deploy. The site is live at `<project>.pages.dev`; `_redirects`
   (`/* /index.html 200`) provides SPA fallback for deep links.

## Option 2 — Wrangler, Pages

```bash
npx wrangler pages deploy dist --project-name skillbridge-ai
```

Requires `wrangler login` (or `CLOUDFLARE_API_TOKEN` in your shell/CI
secrets — never in this repo).

## Option 3 — Wrangler, Workers static assets

The committed `wrangler.toml` serves `./dist` with
`not_found_handling = "single-page-application"`:

```bash
npx wrangler deploy
```

## Option 4 — Git-connected Cloudflare Pages (recommended for this repo)

1. Cloudflare dashboard → Workers & Pages → Create → Pages → Connect to Git.
2. Select this repository, production branch `main`.
3. Framework preset: **None**. Build command: *(empty)*.
   Build output directory: `dist`.
4. Save and deploy. Every push to `main` redeploys automatically.

## Option 5 — Maintainer script (Muse)

```bash
python3 scripts/deploy_pages.py
```

Deploys `dist/` to the `skillbridge-ai` Pages project through the Muse
Cloudflare connector. The script contains no secrets or account IDs;
authentication comes from the connected Cloudflare account. Outside Muse,
use Options 1–4.

## Verify a deployment

All routes must return HTTP 200 (SPA fallback serves `index.html`):

```bash
for p in / /app /features /demo-user /admin /demo-admin /data /security \
         /architecture /presentation /pitchdeck /audit /docs /prompt /login; do
  curl -s -o /dev/null -w "$p %{http_code}\n" "https://skillbridge-ai-1q3.pages.dev$p"
done
```

Then open `/features` and run the checks — the quality gate should report
18/18 passing (12/12 critical).

## Going live with real providers

Until these steps are done, OpenAI/Stripe/Resend/Supabase remain labelled
**SIMULATED** in the app. Never paste secret values into chat, issues, or
this repository — use the platform secret prompt / Supabase Edge Function
secrets.

1. **Supabase** — create a project in Singapore (`ap-southeast-1`); enable
   `pgvector`, `pg_trgm`, `pg_cron`; apply
   `supabase/migrations/0001_skillbridge.sql` (SQL editor or
   `supabase db push`) and verify RLS + formula functions against the live
   database. Note: the migration has not yet been executed against a live
   Postgres, so this apply-and-verify step is required, including
   `auth.uid()`-based policies.
2. **Secrets** (Edge Function secrets only): `OPENAI_API_KEY`,
   `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `RESEND_API_KEY`,
   optional `TURNSTILE_SECRET`, plus `SUPABASE_SERVICE_ROLE_KEY`
   (server-side only). See `.env.example` for the full name list.
3. **Frontend config** (public, RLS-protected): `SUPABASE_URL`,
   `SUPABASE_ANON_KEY`.
4. **Stripe** — start in test mode; configure the webhook endpoint and
   verify signature checking + idempotent event handling before live keys.
5. Re-run the quality gate and update the provider-status table in
   `README.md` only after real calls succeed.
