-- Menambahkan manajemen alamat kirim & pemasangan pada proyek klien
-- Agar klien dapat mengirim alamat lengkap dan admin dapat memverifikasi / mengelolanya

alter table public.client_projects
  add column if not exists alamat_penerima text,
  add column if not exists alamat_telepon text,
  add column if not exists alamat_kirim text,
  add column if not exists alamat_maps_url text,
  add column if not exists alamat_status text not null default 'belum_diisi'
    check (alamat_status in ('belum_diisi', 'menunggu_verifikasi', 'terverifikasi', 'perlu_perbaikan')),
  add column if not exists alamat_catatan_admin text;
