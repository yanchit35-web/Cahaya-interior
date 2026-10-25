-- ============================================================
-- 001_schema.sql — Skema utama Cahaya Interior
-- Urutan: extensions → tipe → tabel → indeks → view
-- ============================================================

-- ─────────────────────────────────────────
-- 0. Extensions
-- ─────────────────────────────────────────
-- uuid-ossp not needed (using gen_random_uuid)
create extension if not exists "pg_net";
create extension if not exists "pg_cron";

-- ─────────────────────────────────────────
-- 1. ENUM / domain
-- ─────────────────────────────────────────
do $$ begin
  create type user_role as enum ('super_admin', 'admin', 'editor');
exception when duplicate_object then null; end $$;

do $$ begin
  create type project_status as enum ('draft', 'published');
exception when duplicate_object then null; end $$;

do $$ begin
  create type lead_status as enum ('new', 'contacted', 'survey', 'deal', 'lost');
exception when duplicate_object then null; end $$;

-- ─────────────────────────────────────────
-- 2. PROFILES (extends auth.users)
-- ─────────────────────────────────────────
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  full_name   text,
  role        user_role not null default 'editor',
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Auto-create profile on sign-up
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, full_name)
  values (new.id, new.raw_user_meta_data->>'full_name');
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ─────────────────────────────────────────
-- 3. SITE SETTINGS (key-value store)
-- ─────────────────────────────────────────
create table if not exists public.site_settings (
  key         text primary key,
  value       jsonb not null default '{}',
  updated_at  timestamptz not null default now()
);

-- Public settings view (only safe-to-expose keys)
create or replace view public.public_settings as
  select key, value
  from public.site_settings
  where key in (
    'brand_name','tagline','logo_path','favicon_path',
    'whatsapp_number','email','address','hours',
    'google_maps_embed','social_instagram','social_facebook',
    'seo_default_title','seo_default_description','analytics_code'
  );

-- ─────────────────────────────────────────
-- 4. PAGES (per-page SEO)
-- ─────────────────────────────────────────
create table if not exists public.pages (
  key                 text primary key,   -- 'home','about','services','portfolio','process','testimonials','contact'
  seo_title           text,
  seo_description     text,
  og_image_path       text,
  updated_at          timestamptz not null default now()
);

-- ─────────────────────────────────────────
-- 5. PAGE SECTIONS (flexible content blocks)
-- ─────────────────────────────────────────
create table if not exists public.page_sections (
  id          uuid primary key default gen_random_uuid(),
  page_key    text not null references public.pages(key) on delete cascade,
  key         text not null,   -- 'hero','stats','features','cta','profile','vision','mission','values'
  content     jsonb not null default '{}',
  sort        int not null default 0,
  is_active   boolean not null default true,
  updated_at  timestamptz not null default now(),
  unique(page_key, key)
);

create index if not exists idx_page_sections_page_key on public.page_sections(page_key, sort);

-- ─────────────────────────────────────────
-- 6. SERVICES
-- ─────────────────────────────────────────
create table if not exists public.services (
  id          uuid primary key default gen_random_uuid(),
  slug        text unique not null,  -- 'kitchen','bedroom','tv','partisi','kanopi','custom'
  icon        text,                  -- remixicon class, e.g. 'ri-home-4-line'
  title       text not null,
  summary     text,
  description text,
  image_path  text,
  sort        int not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index if not exists idx_services_sort on public.services(sort) where is_active = true;

-- ─────────────────────────────────────────
-- 7. PROJECT CATEGORIES
-- ─────────────────────────────────────────
create table if not exists public.project_categories (
  id    uuid primary key default gen_random_uuid(),
  slug  text unique not null,
  name  text not null,
  sort  int not null default 0
);

-- ─────────────────────────────────────────
-- 8. PROJECTS
-- ─────────────────────────────────────────
create table if not exists public.projects (
  id            uuid primary key default gen_random_uuid(),
  slug          text unique not null,
  title         text not null,
  category_id   uuid references public.project_categories(id) on delete set null,
  service_id    uuid references public.services(id) on delete set null,
  summary       text,
  description   text,
  location      text,
  year          int,
  cover_path    text,
  cover_alt     text,
  is_featured   boolean not null default false,
  is_tall       boolean not null default false,  -- for mosaic tall layout
  sort          int not null default 0,
  status        project_status not null default 'draft',
  published_at  timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index if not exists idx_projects_status_sort
  on public.projects(status, sort, category_id);
create index if not exists idx_projects_featured
  on public.projects(is_featured) where status = 'published';

-- ─────────────────────────────────────────
-- 9. PROJECT IMAGES (gallery)
-- ─────────────────────────────────────────
create table if not exists public.project_images (
  id          uuid primary key default gen_random_uuid(),
  project_id  uuid not null references public.projects(id) on delete cascade,
  path        text not null,
  alt         text,
  sort        int not null default 0
);

create index if not exists idx_project_images_project on public.project_images(project_id, sort);

-- ─────────────────────────────────────────
-- 10. PROCESS STEPS
-- ─────────────────────────────────────────
create table if not exists public.process_steps (
  id          uuid primary key default gen_random_uuid(),
  icon        text,
  title       text not null,
  description text,
  sort        int not null default 0,
  is_active   boolean not null default true,
  updated_at  timestamptz not null default now()
);

create index if not exists idx_process_steps_sort on public.process_steps(sort) where is_active = true;

-- ─────────────────────────────────────────
-- 11. TESTIMONIALS
-- ─────────────────────────────────────────
create table if not exists public.testimonials (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,
  project_label  text,
  content        text not null,
  rating         int not null default 5 check (rating between 1 and 5),
  sort           int not null default 0,
  is_active      boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create index if not exists idx_testimonials_sort on public.testimonials(sort) where is_active = true;

-- ─────────────────────────────────────────
-- 12. TEAM MEMBERS
-- ─────────────────────────────────────────
create table if not exists public.team_members (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  role        text,
  bio         text,
  photo_path  text,
  sort        int not null default 0,
  is_active   boolean not null default true,
  updated_at  timestamptz not null default now()
);

-- ─────────────────────────────────────────
-- 13. LEADS
-- ─────────────────────────────────────────
create table if not exists public.leads (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  phone         text not null,
  email         text,
  service_id    uuid references public.services(id) on delete set null,
  service_raw   text,  -- store raw text for fallback
  location      text,
  budget_range  text,
  message       text,
  status        lead_status not null default 'new',
  assigned_to   uuid references public.profiles(id) on delete set null,
  source        text default 'form',
  utm           jsonb default '{}',
  ip_hash       text,  -- hashed, not raw IP
  notes_count   int not null default 0,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index if not exists idx_leads_status_created on public.leads(status, created_at desc);

-- ─────────────────────────────────────────
-- 14. LEAD NOTES
-- ─────────────────────────────────────────
create table if not exists public.lead_notes (
  id          uuid primary key default gen_random_uuid(),
  lead_id     uuid not null references public.leads(id) on delete cascade,
  author_id   uuid references public.profiles(id) on delete set null,
  note        text not null,
  created_at  timestamptz not null default now()
);

create index if not exists idx_lead_notes_lead on public.lead_notes(lead_id, created_at desc);

-- ─────────────────────────────────────────
-- 15. EVENTS (analytics — tanpa data pribadi)
-- ─────────────────────────────────────────
create table if not exists public.events (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,  -- 'wa_click','form_submit','lightbox_open','filter_use'
  page        text,
  meta        jsonb default '{}',
  session_id  text,
  created_at  timestamptz not null default now()
);

create index if not exists idx_events_name_created on public.events(name, created_at);

-- ─────────────────────────────────────────
-- 16. RATE LIMITS (per Edge Function)
-- ─────────────────────────────────────────
create table if not exists public.rate_limits (
  key           text primary key,   -- e.g. 'submit-lead:hash(ip)'
  window_start  timestamptz not null default now(),
  count         int not null default 1
);

-- ─────────────────────────────────────────
-- 17. BUILD STATE (debounce rebuild)
-- ─────────────────────────────────────────
create table if not exists public.build_state (
  id                int primary key default 1 check (id = 1),  -- singleton
  dirty             boolean not null default false,
  dirty_since       timestamptz,
  last_triggered_at timestamptz,
  last_status       text  -- 'pending','triggered','success','error'
);

insert into public.build_state(id, dirty, last_status)
values (1, false, 'idle')
on conflict(id) do nothing;

-- Trigger: mark dirty when content changes
create or replace function public.mark_build_dirty()
returns trigger language plpgsql security definer as $$
begin
  update public.build_state
  set dirty = true, dirty_since = coalesce(dirty_since, now())
  where id = 1;
  return new;
end;
$$;

-- Attach to publishable content tables
do $$
declare
  t text;
begin
  foreach t in array array['services','projects','process_steps','testimonials','team_members','page_sections','pages','site_settings']
  loop
    execute format('
      drop trigger if exists trg_dirty_%I on public.%I;
      create trigger trg_dirty_%I
        after insert or update or delete on public.%I
        for each statement execute function public.mark_build_dirty();
    ', t, t, t, t);
  end loop;
end;
$$;

-- ─────────────────────────────────────────
-- 18. AUDIT LOG
-- ─────────────────────────────────────────
create table if not exists public.audit_log (
  id          bigserial primary key,
  actor_id    uuid references public.profiles(id) on delete set null,
  table_name  text not null,
  row_id      text,
  action      text not null,  -- 'insert','update','delete','publish'
  diff        jsonb,
  created_at  timestamptz not null default now()
);

create index if not exists idx_audit_log_created on public.audit_log(created_at desc);

-- updated_at auto-refresh helper
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;

-- Attach updated_at trigger to tables that have the column
do $$
declare t text;
begin
  foreach t in array array[
    'profiles','site_settings','page_sections','pages',
    'services','projects','process_steps','testimonials',
    'team_members','leads'
  ]
  loop
    execute format('
      drop trigger if exists trg_updated_at_%I on public.%I;
      create trigger trg_updated_at_%I
        before update on public.%I
        for each row execute function public.set_updated_at();
    ', t, t, t, t);
  end loop;
end;
$$;
