-- Mengizinkan user menghapus data konsultasi (leads), proyek klien, dan tagihan belum lunas/dibatalkan miliknya sendiri
-- serta memastikan admin dapat menghapus seluruh data terkait.

drop policy if exists "user hapus leads sendiri" on public.leads;
create policy "user hapus leads sendiri"
  on public.leads for delete
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "user hapus client_projects sendiri" on public.client_projects;
create policy "user hapus client_projects sendiri"
  on public.client_projects for delete
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "user hapus client_transactions sendiri" on public.client_transactions;
create policy "user hapus client_transactions sendiri"
  on public.client_transactions for delete
  to authenticated
  using (auth.uid() = user_id and status_pembayaran in ('menunggu_pembayaran', 'dibatalkan'));
