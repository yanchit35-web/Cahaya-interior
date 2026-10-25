-- ============================================================
-- 002_rls.sql — Row Level Security semua tabel
-- ============================================================

-- ─────────────────────────────────────────
-- Helper: role check
-- ─────────────────────────────────────────
create or replace function public.has_role(roles text[])
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = any(roles::user_role[])
  );
$$;

create or replace function public.is_admin_or_above()
returns boolean language sql stable security definer set search_path = public as $$
  select public.has_role(array['super_admin','admin']);
$$;

create or replace function public.is_editor_or_above()
returns boolean language sql stable security definer set search_path = public as $$
  select public.has_role(array['super_admin','admin','editor']);
$$;

-- ─────────────────────────────────────────
-- PROFILES
-- ─────────────────────────────────────────
alter table public.profiles enable row level security;

create policy "profil bisa dibaca sendiri"
  on public.profiles for select
  using (auth.uid() = id);

create policy "admin bisa baca semua profil"
  on public.profiles for select
  using (public.is_admin_or_above());

create policy "super_admin kelola profil"
  on public.profiles for all
  using (public.has_role(array['super_admin']))
  with check (public.has_role(array['super_admin']));

-- ─────────────────────────────────────────
-- SITE SETTINGS
-- ─────────────────────────────────────────
alter table public.site_settings enable row level security;

-- anon: hanya bisa baca lewat view public_settings
-- RLS pada tabel ini tidak berlaku untuk view (view punya security barrier sendiri)
create policy "admin kelola site_settings"
  on public.site_settings for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- ─────────────────────────────────────────
-- PAGES
-- ─────────────────────────────────────────
alter table public.pages enable row level security;

create policy "publik baca pages"
  on public.pages for select
  using (true);

create policy "admin kelola pages"
  on public.pages for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- ─────────────────────────────────────────
-- PAGE SECTIONS
-- ─────────────────────────────────────────
alter table public.page_sections enable row level security;

create policy "publik baca page_sections aktif"
  on public.page_sections for select
  using (is_active = true);

create policy "editor kelola page_sections"
  on public.page_sections for all
  using (public.is_editor_or_above())
  with check (public.is_editor_or_above());

-- ─────────────────────────────────────────
-- SERVICES
-- ─────────────────────────────────────────
alter table public.services enable row level security;

create policy "publik baca services aktif"
  on public.services for select
  using (is_active = true);

create policy "editor kelola services"
  on public.services for all
  using (public.is_editor_or_above())
  with check (public.is_editor_or_above());

-- ─────────────────────────────────────────
-- PROJECT CATEGORIES
-- ─────────────────────────────────────────
alter table public.project_categories enable row level security;

create policy "publik baca project_categories"
  on public.project_categories for select
  using (true);

create policy "admin kelola project_categories"
  on public.project_categories for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- ─────────────────────────────────────────
-- PROJECTS
-- ─────────────────────────────────────────
alter table public.projects enable row level security;

create policy "publik baca proyek terbit"
  on public.projects for select
  using (status = 'published');

create policy "admin kelola semua proyek"
  on public.projects for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

create policy "editor kelola draft proyek"
  on public.projects for all
  using (public.has_role(array['editor']) and status = 'draft')
  with check (public.has_role(array['editor']) and status = 'draft');

-- ─────────────────────────────────────────
-- PROJECT IMAGES
-- ─────────────────────────────────────────
alter table public.project_images enable row level security;

-- hanya tampil jika proyek-nya published (join check via function)
create policy "publik baca gambar proyek terbit"
  on public.project_images for select
  using (
    exists (
      select 1 from public.projects p
      where p.id = project_id and p.status = 'published'
    )
  );

create policy "editor kelola project_images"
  on public.project_images for all
  using (public.is_editor_or_above())
  with check (public.is_editor_or_above());

-- ─────────────────────────────────────────
-- PROCESS STEPS
-- ─────────────────────────────────────────
alter table public.process_steps enable row level security;

create policy "publik baca process_steps aktif"
  on public.process_steps for select
  using (is_active = true);

create policy "editor kelola process_steps"
  on public.process_steps for all
  using (public.is_editor_or_above())
  with check (public.is_editor_or_above());

-- ─────────────────────────────────────────
-- TESTIMONIALS
-- ─────────────────────────────────────────
alter table public.testimonials enable row level security;

create policy "publik baca testimoni aktif"
  on public.testimonials for select
  using (is_active = true);

create policy "editor kelola testimonials"
  on public.testimonials for all
  using (public.is_editor_or_above())
  with check (public.is_editor_or_above());

-- ─────────────────────────────────────────
-- TEAM MEMBERS
-- ─────────────────────────────────────────
alter table public.team_members enable row level security;

create policy "publik baca team_members aktif"
  on public.team_members for select
  using (is_active = true);

create policy "editor kelola team_members"
  on public.team_members for all
  using (public.is_editor_or_above())
  with check (public.is_editor_or_above());

-- ─────────────────────────────────────────
-- LEADS — tidak bisa dibaca publik sama sekali
-- ─────────────────────────────────────────
alter table public.leads enable row level security;

-- Insert hanya lewat Edge Function dengan service_role, sehingga tidak ada policy insert publik
create policy "admin baca dan kelola leads"
  on public.leads for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- ─────────────────────────────────────────
-- LEAD NOTES
-- ─────────────────────────────────────────
alter table public.lead_notes enable row level security;

create policy "admin kelola lead_notes"
  on public.lead_notes for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- ─────────────────────────────────────────
-- EVENTS
-- ─────────────────────────────────────────
alter table public.events enable row level security;

-- Insert hanya lewat Edge Function (service_role), tidak ada publik insert
create policy "admin baca events"
  on public.events for select
  using (public.is_admin_or_above());

-- ─────────────────────────────────────────
-- RATE LIMITS
-- ─────────────────────────────────────────
alter table public.rate_limits enable row level security;
-- Hanya Edge Function (service_role) yang bisa akses, tidak ada policy publik/user

-- ─────────────────────────────────────────
-- BUILD STATE
-- ─────────────────────────────────────────
alter table public.build_state enable row level security;

create policy "admin baca build_state"
  on public.build_state for select
  using (public.is_admin_or_above());

-- Trigger-deploy Edge Function memakai service_role untuk update

-- ─────────────────────────────────────────
-- AUDIT LOG
-- ─────────────────────────────────────────
alter table public.audit_log enable row level security;

create policy "admin baca audit_log"
  on public.audit_log for select
  using (public.is_admin_or_above());
-- Insert dilakukan via service_role dari trigger/Edge Function
