-- ============================================================
-- 20261226000001_skripsi_alignment.sql
-- Penyesuaian skema basis data dengan rancangan Skripsi:
-- 1. Tabel estimator_rates (tarif dasar & faktor material) + RLS
-- 2. Kolom design_style pada projects (filter gaya desain)
-- 3. Kolom estimasi_min, estimasi_max, consent_at pada leads
-- ============================================================

-- 1. ENUM satuan estimator
do $$ begin
  create type estimator_unit as enum ('m2', 'unit', 'paket');
exception when duplicate_object then null; end $$;

-- 2. TABEL estimator_rates
create table if not exists public.estimator_rates (
  id              uuid primary key default gen_random_uuid(),
  service_id      uuid references public.services(id) on delete set null,
  jenis_pekerjaan text not null,
  material_label  text not null default 'Multipleks + HPL',
  satuan          estimator_unit not null default 'm2',
  tarif_dasar     numeric not null check (tarif_dasar > 0),
  faktor_material numeric not null default 1.0 check (faktor_material > 0),
  is_active       boolean not null default true,
  berlaku_mulai   date not null default current_date,
  sort            int not null default 0,
  updated_at      timestamptz not null default now()
);

create index if not exists idx_estimator_rates_active
  on public.estimator_rates(is_active, sort);

-- Trigger updated_at jika fungsi set_updated_at sudah ada, atau buat aman
create or replace function public.touch_estimator_rates_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_estimator_rates_updated_at on public.estimator_rates;
create trigger trg_estimator_rates_updated_at
  before update on public.estimator_rates
  for each row execute function public.touch_estimator_rates_updated_at();

-- Kebijakan RLS estimator_rates (Tabel 3.5 Skripsi)
alter table public.estimator_rates enable row level security;

drop policy if exists "Public can read active estimator rates" on public.estimator_rates;
create policy "Public can read active estimator rates"
  on public.estimator_rates
  for select
  using (is_active = true);

drop policy if exists "Admins can manage estimator rates" on public.estimator_rates;
create policy "Admins can manage estimator rates"
  on public.estimator_rates
  for all
  to authenticated
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and role in ('super_admin', 'admin', 'editor')
    )
  )
  with check (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and role in ('super_admin', 'admin', 'editor')
    )
  );

-- Seed data awal estimator_rates (jika masih kosong)
insert into public.estimator_rates (jenis_pekerjaan, material_label, satuan, tarif_dasar, faktor_material, is_active, sort)
select v.jenis_pekerjaan, v.material_label, v.satuan::estimator_unit, v.tarif_dasar, v.faktor_material, true, v.sort
from (values
  ('Kitchen Set', 'Multipleks + HPL', 'm2', 2400000, 1.00, 1),
  ('Kitchen Set', 'PVC Board Anti Air + HPL', 'm2', 2400000, 1.25, 2),
  ('Kitchen Set', 'Multipleks + Duco', 'm2', 2400000, 1.35, 3),
  ('Bedroom Set / Wardrobe', 'Multipleks + HPL', 'm2', 2200000, 1.00, 4),
  ('Bedroom Set / Wardrobe', 'Blockboard + HPL', 'm2', 2200000, 0.90, 5),
  ('TV Backdrop & Living Room', 'Multipleks + HPL + LED', 'm2', 1950000, 1.00, 6),
  ('TV Backdrop & Living Room', 'WPC Fluted Panel + HPL', 'm2', 1950000, 1.15, 7),
  ('Partisi & Penyekat Ruang', 'Multipleks + HPL', 'm2', 1650000, 1.00, 8),
  ('Partisi & Penyekat Ruang', 'Rangka Besi Hollow + Kaca/Kayu', 'm2', 1650000, 1.20, 9),
  ('Kanopi & Eksterior', 'Besi Hollow + Atap Alderon', 'm2', 850000, 1.00, 10),
  ('Custom Furniture Full Interior', 'Paket Ruang Standar', 'paket', 18000000, 1.00, 11)
) as v(jenis_pekerjaan, material_label, satuan, tarif_dasar, faktor_material, sort)
where not exists (select 1 from public.estimator_rates);

-- 3. Kolom design_style pada projects (filter gaya desain)
alter table public.projects
  add column if not exists design_style text default 'Modern Minimalis';

-- 4. Kolom estimasi_min, estimasi_max, consent_at pada leads
alter table public.leads
  add column if not exists estimasi_min numeric,
  add column if not exists estimasi_max numeric,
  add column if not exists consent_at timestamptz;
