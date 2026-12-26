-- ============================================================
-- 20261226000013_design_approval_pdf_and_reports.sql
-- 1. Tambah persetujuan desain & upload desain klien (PDF/JPG) pada client_projects
-- 2. Izinkan format PDF pada bucket media + policy upload desain klien
-- ============================================================

-- 1. Kolom persetujuan desain & referensi desain dari klien
alter table public.client_projects
  add column if not exists desain_approval_status text not null default 'menunggu'
    check (desain_approval_status in ('menunggu', 'disetujui', 'revisi')),
  add column if not exists desain_client_note text,
  add column if not exists client_design_url text,
  add column if not exists client_design_name text;

-- 2. Update bucket media agar mendukung PDF selain gambar
update storage.buckets
set allowed_mime_types = array['image/jpeg','image/png','image/webp','image/avif','application/pdf'],
    file_size_limit = 10485760 -- 10 MB
where id = 'media';

-- 3. Policy: Klien boleh upload referensi desain (PDF/JPG) ke folder client-designs/<uid>/
drop policy if exists "user upload referensi desain sendiri" on storage.objects;
create policy "user upload referensi desain sendiri"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'media'
    and (storage.foldername(name))[1] = 'client-designs'
    and (storage.foldername(name))[2] = auth.uid()::text
  );
