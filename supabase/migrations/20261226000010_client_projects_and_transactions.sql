-- ============================================================
-- 20261226000010_client_projects_and_transactions.sql
-- Tabel progres pengerjaan proyek klien, keputusan akhir harga,
-- model desain, dan riwayat transaksi pembayaran
-- ============================================================

-- 1. TABEL client_projects
create table if not exists public.client_projects (
  id                     uuid primary key default gen_random_uuid(),
  user_id                uuid not null references auth.users(id) on delete cascade,
  lead_id                uuid references public.leads(id) on delete set null,
  judul_proyek           text not null,
  jenis_layanan          text not null,
  lokasi                 text,
  tahap_pengerjaan       text not null default 'survei'
    check (tahap_pengerjaan in ('survei', 'desain_3d', 'produksi', 'instalasi', 'selesai')),
  persentase_progres     int not null default 15
    check (persentase_progres between 0 and 100),
  catatan_progres        text,
  estimasi_awal          numeric,
  harga_akhir            numeric,
  keputusan_harga_status text not null default 'menunggu'
    check (keputusan_harga_status in ('menunggu', 'disetujui', 'revisi')),
  catatan_harga          text,
  desain_model_judul     text,
  desain_model_url       text,
  desain_link_eksternal  text,
  estimasi_selesai       date,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now()
);

create index if not exists idx_client_projects_user on public.client_projects(user_id, created_at desc);

create or replace function public.touch_client_projects_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_client_projects_updated_at on public.client_projects;
create trigger trg_client_projects_updated_at
  before update on public.client_projects
  for each row execute function public.touch_client_projects_updated_at();

-- 2. TABEL client_transactions
create table if not exists public.client_transactions (
  id                uuid primary key default gen_random_uuid(),
  project_id        uuid not null references public.client_projects(id) on delete cascade,
  user_id           uuid not null references auth.users(id) on delete cascade,
  kode_transaksi    text not null,
  termin            text not null,
  jumlah            numeric not null check (jumlah > 0),
  metode_pembayaran text not null default 'Transfer Bank',
  status_pembayaran text not null default 'lunas'
    check (status_pembayaran in ('lunas', 'menunggu_verifikasi', 'dibatalkan')),
  tanggal_bayar     timestamptz not null default now(),
  bukti_url         text,
  catatan           text,
  created_at        timestamptz not null default now()
);

create index if not exists idx_client_transactions_user on public.client_transactions(user_id, tanggal_bayar desc);
create index if not exists idx_client_transactions_project on public.client_transactions(project_id, tanggal_bayar desc);

-- 3. RLS POLICIES
alter table public.client_projects enable row level security;
alter table public.client_transactions enable row level security;

-- Admin kelola semua client_projects
drop policy if exists "admin kelola client_projects" on public.client_projects;
create policy "admin kelola client_projects"
  on public.client_projects for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- User baca proyek miliknya
drop policy if exists "user baca client_projects sendiri" on public.client_projects;
create policy "user baca client_projects sendiri"
  on public.client_projects for select
  to authenticated
  using (auth.uid() = user_id);

-- User hanya bisa memperbarui keputusan_harga_status & catatan_harga miliknya
drop policy if exists "user konfirmasi harga client_projects sendiri" on public.client_projects;
create policy "user konfirmasi harga client_projects sendiri"
  on public.client_projects for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Admin kelola semua client_transactions
drop policy if exists "admin kelola client_transactions" on public.client_transactions;
create policy "admin kelola client_transactions"
  on public.client_transactions for all
  using (public.is_admin_or_above())
  with check (public.is_admin_or_above());

-- User baca riwayat transaksi miliknya
drop policy if exists "user baca client_transactions sendiri" on public.client_transactions;
create policy "user baca client_transactions sendiri"
  on public.client_transactions for select
  to authenticated
  using (auth.uid() = user_id);
