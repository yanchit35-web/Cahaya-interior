-- Izinkan publik memasukkan data konsultasi baru ke tabel leads (sesuai Tabel 3.5 Skripsi)
-- Publik tetap TIDAK bisa membaca, mengubah, atau menghapus data leads
drop policy if exists "Public can insert leads" on public.leads;
create policy "Public can insert leads"
  on public.leads
  for insert
  to anon, authenticated
  with check (
    status = 'new'
    and length(trim(name)) >= 2
    and length(trim(phone)) >= 9
  );
