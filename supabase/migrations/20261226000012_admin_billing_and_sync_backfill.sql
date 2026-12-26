-- ============================================================
-- 20261226000012_admin_billing_and_sync_backfill.sql
-- 1. Tambah kolom rekening_tujuan & status 'menunggu_pembayaran' pada client_transactions
-- 2. Izinkan user menyetujui & mengunggah bukti bayar pada tagihan yang dibuat Admin
-- 3. Backfill leads berstatus survey/deal yang sudah ada ke client_projects
-- ============================================================

-- 1. Tambah kolom rekening_tujuan
alter table public.client_transactions
  add column if not exists rekening_tujuan text;

-- Perbarui check constraint status_pembayaran agar mendukung 'menunggu_pembayaran'
alter table public.client_transactions
  drop constraint if exists client_transactions_status_pembayaran_check;

alter table public.client_transactions
  add constraint client_transactions_status_pembayaran_check
  check (status_pembayaran in ('menunggu_pembayaran', 'menunggu_verifikasi', 'lunas', 'dibatalkan'));

-- 2. RLS: User boleh update tagihan miliknya dari menunggu_pembayaran -> menunggu_verifikasi
drop policy if exists "user bayar tagihan sendiri" on public.client_transactions;
create policy "user bayar tagihan sendiri"
  on public.client_transactions
  for update
  to authenticated
  using (
    auth.uid() = user_id
    and status_pembayaran in ('menunggu_pembayaran', 'menunggu_verifikasi')
  )
  with check (
    auth.uid() = user_id
    and status_pembayaran = 'menunggu_verifikasi'
  );

-- 3. Backfill leads yang sudah berstatus survey/deal namun belum punya client_projects
insert into public.client_projects (
  user_id,
  lead_id,
  judul_proyek,
  jenis_layanan,
  lokasi,
  tahap_pengerjaan,
  persentase_progres,
  catatan_progres,
  estimasi_awal
)
select
  l.user_id,
  l.id,
  coalesce(nullif(trim(l.service_raw), ''), 'Proyek Interior') || ' — ' || coalesce(nullif(trim(l.location), ''), l.name),
  coalesce(nullif(trim(l.service_raw), ''), 'Custom Interior'),
  l.location,
  case when l.status = 'deal' then 'desain_3d' else 'survei' end,
  case when l.status = 'deal' then 35 else 20 end,
  case when l.status = 'deal'
    then 'Proyek disepakati, masuk tahap penyusunan Desain 3D & RAB final.'
    else 'Jadwal survei lokasi & pengukuran presisi sedang diproses.'
  end,
  coalesce(l.estimasi_max, l.estimasi_min)
from public.leads l
where l.user_id is not null
  and l.status in ('survey', 'deal')
  and not exists (
    select 1 from public.client_projects cp where cp.lead_id = l.id
  );
