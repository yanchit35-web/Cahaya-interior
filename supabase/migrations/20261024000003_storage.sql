-- ============================================================
-- 003_storage.sql — Supabase Storage buckets & policies
-- ============================================================

-- Bucket: media (gambar portofolio, layanan, profil — public read)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'media',
  'media',
  true,
  8388608,  -- 8 MB
  array['image/jpeg','image/png','image/webp','image/avif']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Policy: siapa pun bisa membaca file di bucket media (public bucket)
create policy "media publik dibaca"
  on storage.objects for select
  using (bucket_id = 'media');

-- Policy: hanya editor ke atas yang bisa upload
create policy "editor bisa upload media"
  on storage.objects for insert
  with check (
    bucket_id = 'media'
    and public.is_editor_or_above()
  );

-- Policy: hanya editor ke atas yang bisa update (pisah dari delete)
create policy "editor bisa ubah media"
  on storage.objects for update
  using (
    bucket_id = 'media'
    and public.is_editor_or_above()
  );

-- Policy: hanya editor ke atas yang bisa hapus
create policy "editor bisa hapus media"
  on storage.objects for delete
  using (
    bucket_id = 'media'
    and public.is_editor_or_above()
  );
