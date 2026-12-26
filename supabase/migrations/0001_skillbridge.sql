-- SkillBridge AI — production backend migration (Supabase Postgres)
-- Apply when a Supabase project is provided. The Cloudflare demo runs without
-- this (deterministic SIMULATED providers, localStorage sandbox).
-- Invariants: SQL is system of record; institution_id from JWT/membership;
-- RLS enabled AND forced on every tenant table; audit_events append-only;
-- n<10 suppressed; AI proposes, humans authorize, code executes.

create extension if not exists pgcrypto;
create extension if not exists vector;
create extension if not exists pg_trgm;

-- ---------- Tenancy / identity ----------
create table institutions (
  id uuid primary key default gen_random_uuid(),
  name text not null, is_demo boolean not null default false,
  region text not null default 'ap-southeast-1', -- Singapore
  ai_enabled boolean not null default true,
  daily_ai_token_budget int not null default 200000,
  created_at timestamptz not null default now());
create table profiles (
  id uuid primary key, -- = auth.users.id
  display_name text, created_at timestamptz not null default now());
create table roles (name text primary key);
insert into roles values ('INSTITUTION_ADMIN'),('PROGRAM_LEAD'),('COUNSELOR'),
  ('STUDENT'),('EMPLOYER_PARTNER'),('PLATFORM_ADMIN');
create table permissions (name text primary key);
create table role_permissions (
  role_name text references roles(name), permission_name text references permissions(name),
  primary key (role_name, permission_name));
create table memberships (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  user_id uuid not null references profiles(id),
  role_name text not null references roles(name),
  unique (institution_id, user_id));

-- ---------- Curriculum / taxonomy ----------
create table programs (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  name text not null, name_bn text, is_demo boolean not null default false,
  unique (institution_id, name));
create table courses (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  name text not null, credits numeric not null default 3 check (credits > 0));
create table program_courses (
  program_id uuid references programs(id), course_id uuid references courses(id),
  primary key (program_id, course_id));
create table learning_outcomes (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references courses(id), text text not null);
create table skills (
  id uuid primary key default gen_random_uuid(),
  name text not null, taxonomy_version text not null default 'taxonomy-v1',
  unique (name, taxonomy_version));
create table skill_aliases (
  skill_id uuid references skills(id), lang text not null check (lang in ('en','bn')),
  alias text not null, primary key (skill_id, lang, alias));
create index skill_aliases_trgm on skill_aliases using gin (alias gin_trgm_ops);
create table course_skills (
  course_id uuid references courses(id), skill_id uuid references skills(id),
  depth numeric not null check (depth in (0, 0.33, 0.66, 1)),
  primary key (course_id, skill_id));

-- ---------- Labor market ----------
create table employers (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id), name text not null, sector text);
create table job_requirements (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  employer_id uuid references employers(id),
  title text not null, location text,
  salary_min_bdt int check (salary_min_bdt >= 0),
  salary_max_bdt int check (salary_max_bdt >= salary_min_bdt),
  posted_at timestamptz not null default now(),
  source text not null default 'csv', -- csv | paste | feed(simulated)
  raw_text text, -- untrusted data; can never change rules/tenant/role
  is_demo boolean not null default false);
create index job_req_inst_posted on job_requirements (institution_id, posted_at desc);
create table requirement_skills (
  requirement_id uuid references job_requirements(id),
  skill_id uuid references skills(id),
  importance int not null check (importance between 1 and 5),
  primary key (requirement_id, skill_id));
create table mapping_reviews (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  raw_text text not null, suggested_skill_id uuid references skills(id),
  confidence numeric check (confidence between 0 and 1),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  reviewed_by uuid references profiles(id), created_at timestamptz not null default now());

-- ---------- Students / outcomes ----------
create table cohorts (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id), name text not null);
create table students (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  program_id uuid references programs(id), cohort_id uuid references cohorts(id),
  display_name text, is_adult boolean not null default true,
  guardian_consent boolean not null default false,
  employer_visible_consent boolean not null default false,
  -- under-18 students are never employer-visible:
  check (employer_visible_consent = false or is_adult = true));
create table student_skills (
  student_id uuid references students(id), skill_id uuid references skills(id),
  level numeric not null check (level between 0 and 3),
  evidence text, verified_by uuid references profiles(id),
  primary key (student_id, skill_id));
create table career_goals (
  id uuid primary key default gen_random_uuid(),
  student_id uuid references students(id), target_role text not null);
create table learning_plans (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  student_id uuid references students(id), target_role text,
  status text not null default 'pending_counselor'
    check (status in ('pending_counselor','approved','rejected')),
  payload jsonb not null default '{}', created_at timestamptz not null default now());
create table graduate_outcomes (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  program_id uuid references programs(id), cohort_id uuid references cohorts(id),
  status text check (status in ('employed','further_study','seeking','other','non_responder')),
  role text, salary_band text, months_to_employment int,
  self_reported boolean not null default true, consent boolean not null default false,
  responded_at timestamptz);
create table surveys (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  kind text not null, sent_at timestamptz not null default now());
create table consent_ledger (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  subject_id uuid not null, purpose text not null, granted boolean not null,
  ts timestamptz not null default now());

-- ---------- Proposals / AI governance ----------
create table curriculum_proposals (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  program_id uuid references programs(id), skill_id uuid references skills(id),
  title text not null, reason text,
  status text not null default 'draft'
    check (status in ('draft','approved','rejected','applied')),
  created_by uuid references profiles(id), created_at timestamptz not null default now());
create table knowledge_documents (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  title text not null, version text, lang text check (lang in ('EN','BN')),
  body text not null, is_demo boolean not null default false);
create table knowledge_chunks (
  id uuid primary key default gen_random_uuid(),
  document_id uuid references knowledge_documents(id),
  chunk_text text not null, embedding vector(1536),
  metadata jsonb not null default '{}');
create index knowledge_chunks_hnsw on knowledge_chunks
  using hnsw (embedding vector_cosine_ops);
create index knowledge_chunks_trgm on knowledge_chunks
  using gin (chunk_text gin_trgm_ops);
create table retrieval_records (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id),
  query text, chunk_ids uuid[], ts timestamptz not null default now());
create table ai_sessions (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id),
  user_id uuid references profiles(id), summary text,
  created_at timestamptz not null default now());
create table ai_actions (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  agent text not null, intent text, summary text,
  status text not null default 'proposed'
    check (status in ('proposed','needs_review','approved','rejected','executed','failed','expired')),
  risk_level text check (risk_level in ('low','medium','high')),
  confidence numeric check (confidence between 0 and 1),
  requires_approval boolean not null default true,
  injection_flag boolean not null default false,
  payload jsonb not null default '{}', sources jsonb not null default '[]',
  created_at timestamptz not null default now());
create table ai_approvals (
  id uuid primary key default gen_random_uuid(),
  ai_action_id uuid references ai_actions(id),
  approver uuid references profiles(id),
  decision text check (decision in ('approved','rejected','edited')),
  ts timestamptz not null default now());
create table approval_policies (
  institution_id uuid primary key references institutions(id),
  auto_send_low_risk boolean not null default false,
  daily_auto_send_cap int not null default 0, kill_switch boolean not null default false);
create table ai_cache (
  cache_key text primary key, -- sha256(institution+task+inputs+data_version)
  institution_id uuid references institutions(id),
  response jsonb not null, expires_at timestamptz not null);
create table ai_model_policy (
  task text primary key, model text not null, fallback_model text);
insert into ai_model_policy values
  ('routing','gpt-4o-mini','gpt-4o-mini'),('extraction','gpt-4o-mini','gpt-4o'),
  ('coaching','gpt-4o-mini','gpt-4o'),('analysis','gpt-4o','gpt-4o-mini');

-- ---------- Ops ----------
create table jobs (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id), kind text not null,
  status text not null default 'queued'
    check (status in ('queued','running','done','failed','dead_letter')),
  attempts int not null default 0, payload jsonb not null default '{}',
  run_after timestamptz not null default now());
create table automations (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  name text not null, trigger_desc text, enabled boolean not null default true);
create table automation_runs (
  id uuid primary key default gen_random_uuid(),
  automation_id uuid references automations(id),
  status text not null, detail text, ts timestamptz not null default now());
create table notifications (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id),
  user_id uuid references profiles(id), body text, read_at timestamptz);
create table email_outbox (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references institutions(id),
  to_addr text not null, subject text, body text,
  status text not null default 'pending_approval'
    check (status in ('pending_approval','approved','sent','failed','demo')),
  created_at timestamptz not null default now());
create table audit_events (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id),
  actor uuid, actor_role text, action text not null,
  resource text, resource_id text, origin text
    check (origin in ('human','ai-proposed','system')),
  approval_state text, metadata jsonb not null default '{}',
  ts timestamptz not null default now());
-- append-only:
create or replace function forbid_audit_mutation() returns trigger
language plpgsql as $$ begin raise exception 'audit_events is append-only'; end $$;
create trigger audit_no_update before update or delete on audit_events
  for each row execute function forbid_audit_mutation();
create table system_events (
  id uuid primary key default gen_random_uuid(), kind text, detail jsonb,
  ts timestamptz not null default now());
create table stripe_events (
  id text primary key, -- Stripe event id: idempotent webhook handling
  type text, payload jsonb, processed_at timestamptz not null default now());
create table feature_claims (
  id text primary key, claim text not null,
  status text check (status in ('IMPLEMENTED','SIMULATED','EXTENSIBLE')),
  verify_path text, expected text);
create table quality_gate_runs (
  id uuid primary key default gen_random_uuid(),
  results jsonb not null, passed boolean not null,
  ts timestamptz not null default now());
create table demo_sessions (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references institutions(id),
  ip_hash text, ai_calls int not null default 0,
  expires_at timestamptz not null default now() + interval '24 hours');

-- ---------- Membership helper + RLS (enabled AND forced) ----------
create or replace function current_institution_ids() returns setof uuid
language sql stable security definer set search_path = public as $$
  select institution_id from memberships where user_id = auth.uid() $$;

do $$
declare t text;
begin
  foreach t in array array['institutions','memberships','programs','courses',
    'employers','job_requirements','mapping_reviews','cohorts','students',
    'learning_plans','graduate_outcomes','surveys','consent_ledger',
    'curriculum_proposals','knowledge_documents','ai_sessions','ai_actions',
    'jobs','automations','notifications','email_outbox','audit_events',
    'demo_sessions','retrieval_records','ai_cache']
  loop
    execute format('alter table %I enable row level security', t);
    execute format('alter table %I force row level security', t);
  end loop;
end $$;
-- Tenant policy pattern (repeat per tenant table in production hardening):
--   create policy tenant_isolation on programs
--     using (institution_id in (select current_institution_ids()))
--     with check (institution_id in (select current_institution_ids()));
-- anon role gets NO tenant-table access; public pages use security-invoker
-- views over is_demo = true rows only.
revoke all on all tables in schema public from anon;

-- ---------- Deterministic formula functions (system of record) ----------
create or replace function demand_weight(importance int, age_days numeric)
returns numeric language sql immutable as
$$ select importance * power(0.5, age_days / 90.0) $$;

create or replace function skill_demand(p_institution uuid)
returns table (skill_id uuid, demand numeric)
language sql stable security definer set search_path = public as $$
  select rs.skill_id,
         sum(demand_weight(rs.importance,
             extract(epoch from (now() - jr.posted_at)) / 86400.0))
  from job_requirements jr
  join requirement_skills rs on rs.requirement_id = jr.id
  where jr.institution_id = p_institution
    and p_institution in (select current_institution_ids())
  group by rs.skill_id $$;

create or replace function program_coverage(p_program uuid)
returns numeric language sql stable security definer set search_path = public as $$
  with depth as (
    select cs.skill_id, max(cs.depth) as d
    from program_courses pc join course_skills cs on cs.course_id = pc.course_id
    where pc.program_id = p_program group by cs.skill_id),
  dem as (select * from skill_demand(
    (select institution_id from programs where id = p_program)))
  select case when sum(dem.demand) = 0 then 0
              else sum(dem.demand * coalesce(depth.d, 0)) / sum(dem.demand) end
  from dem left join depth on depth.skill_id = dem.skill_id $$;

create or replace function program_gaps(p_program uuid)
returns table (skill_id uuid, demand_share numeric, depth numeric)
language sql stable security definer set search_path = public as $$
  with depth as (
    select cs.skill_id, max(cs.depth) as d
    from program_courses pc join course_skills cs on cs.course_id = pc.course_id
    where pc.program_id = p_program group by cs.skill_id),
  dem as (select * from skill_demand(
    (select institution_id from programs where id = p_program))),
  tot as (select sum(demand) as t from dem)
  select dem.skill_id, dem.demand / tot.t, coalesce(depth.d, 0)
  from dem cross join tot left join depth on depth.skill_id = dem.skill_id
  where dem.demand / tot.t >= 0.02 and coalesce(depth.d, 0) < 0.5
  order by dem.demand desc $$;

-- placement_rate with response rate; n<10 suppressed (null + flag)
create or replace function outcome_metrics(p_institution uuid)
returns table (placement_rate numeric, response_rate numeric,
               respondents int, suppressed boolean)
language sql stable security definer set search_path = public as $$
  with g as (select * from graduate_outcomes where institution_id = p_institution
             and p_institution in (select current_institution_ids())),
  r as (select * from g where status <> 'non_responder')
  select case when (select count(*) from r) < 10 then null
              else (select count(*) filter
                      (where status in ('employed','further_study'))::numeric
                    from r) / (select count(*) from r) end,
         case when (select count(*) from g) = 0 then 0
              else (select count(*) from r)::numeric / (select count(*) from g) end,
         (select count(*)::int from r),
         (select count(*) from r) < 10 $$;

-- Approval-gated apply: only an approved proposal can change curriculum.
create or replace function approve_curriculum_proposal(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update curriculum_proposals set status = 'approved'
   where id = p_id and status = 'draft'
     and institution_id in (select current_institution_ids());
  if not found then raise exception 'proposal not approvable'; end if;
  insert into audit_events (institution_id, actor, action, resource, resource_id, origin, approval_state)
  select institution_id, auth.uid(), 'proposal.approved', 'curriculum_proposal',
         p_id::text, 'human', 'approved' from curriculum_proposals where id = p_id;
end $$;

create or replace function apply_proposal(p_id uuid)
returns numeric language plpgsql security definer set search_path = public as $$
declare v_program uuid; v_skill uuid; v_course uuid;
begin
  select program_id, skill_id into v_program, v_skill
    from curriculum_proposals
   where id = p_id and status = 'approved'
     and institution_id in (select current_institution_ids());
  if v_program is null then raise exception 'only approved proposals can be applied'; end if;
  select course_id into v_course from program_courses
   where program_id = v_program limit 1;
  insert into course_skills (course_id, skill_id, depth) values (v_course, v_skill, 0.66)
  on conflict (course_id, skill_id) do update set depth = greatest(course_skills.depth, 0.66);
  update curriculum_proposals set status = 'applied' where id = p_id;
  insert into audit_events (institution_id, actor, action, resource, resource_id, origin, approval_state)
  select institution_id, auth.uid(), 'proposal.applied', 'curriculum_proposal',
         p_id::text, 'human', 'approved' from curriculum_proposals where id = p_id;
  return program_coverage(v_program); -- coverage recomputed by SQL
end $$;
-- approve_ai_action / execute_approved_action follow the same pattern:
-- state machine proposed -> needs_review -> approved|rejected -> executed|failed|expired,
-- permission-checked, audited, never authorized by LLM output.
