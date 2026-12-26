-- Menambahkan ongkos kirim dan budget manual pada tabel leads dan client_projects
-- Agar saat mulai konsultasi alamat sudah tercatat untuk perhitungan ongkos kirim,
-- serta budget / nominal pembayaran dapat diisi manual oleh admin maupun klien.

alter table public.leads
  add column if not exists ongkos_kirim bigint not null default 0,
  add column if not exists budget_manual bigint;

alter table public.client_projects
  add column if not exists ongkos_kirim bigint not null default 0;
