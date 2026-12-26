-- ============================================================
-- 20261226000009_user_and_admin_auth.sql
-- Memisahkan hak akses & alur login User (Klien) vs Admin
-- ============================================================

-- 1. Tambah kolom phone pada profiles & set default role menjadi 'user'
alter table public.profiles
  add column if not exists phone text;

alter table public.profiles
  alter column role set default 'user'::user_role;

-- 2. Tambah kolom user_id pada leads agar riwayat konsultasi user terhubung ke akunnya
alter table public.leads
  add column if not exists user_id uuid references auth.users(id) on delete set null;

create index if not exists idx_leads_user_id on public.leads(user_id, created_at desc);

-- 3. Perbarui trigger handle_new_user agar pendaftaran baru selalu mendapat role 'user'
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, full_name, phone, role)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data->>'full_name'), ''), split_part(new.email, '@', 1)),
    nullif(trim(new.raw_user_meta_data->>'phone'), ''),
    'user'::user_role
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- 4. Pastikan user bisa memperbarui profil sendiri (full_name & phone) tanpa bisa mengubah role
drop policy if exists "user update profil sendiri" on public.profiles;
create policy "user update profil sendiri"
  on public.profiles
  for update
  to authenticated
  using (auth.uid() = id)
  with check (
    auth.uid() = id
    and role = (select p.role from public.profiles p where p.id = auth.uid())
  );

-- 5. Izinkan user membaca riwayat konsultasi (leads) miliknya sendiri
drop policy if exists "user baca leads sendiri" on public.leads;
create policy "user baca leads sendiri"
  on public.leads
  for select
  to authenticated
  using (auth.uid() = user_id);

-- 6. Perbarui policy insert publik pada leads agar user login boleh menyertakan user_id sendiri
drop policy if exists "Public can insert leads" on public.leads;
create policy "Public can insert leads"
  on public.leads
  for insert
  to anon, authenticated
  with check (
    status = 'new'
    and length(trim(name)) >= 2
    and length(trim(phone)) >= 9
    and (user_id is null or user_id = auth.uid())
  );
