-- Memperbaiki fungsi is_admin() yang belum ada, menambah pelacakan sesi/status login untuk Admin,
-- serta pencabutan sesi otomatis saat Admin mengganti password atau menghapus akun klien.

-- 1. Pastikan fungsi public.is_admin() tersedia (alias ke public.is_admin_or_above())
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_admin_or_above();
$$;

-- 2. Tambah kolom session_revoked_at pada profiles untuk memaksa logout tab klien yang masih terbuka
alter table public.profiles
  add column if not exists session_revoked_at timestamptz;

-- 3. Daftar akun lengkap dengan status login & jumlah sesi aktif
drop function if exists public.admin_list_client_accounts();
create or replace function public.admin_list_client_accounts()
returns table (
  id uuid,
  email text,
  full_name text,
  phone text,
  role text,
  created_at timestamptz,
  last_sign_in_at timestamptz,
  active_sessions bigint,
  can_login boolean
)
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not public.is_admin_or_above() then
    raise exception 'Akses ditolak: hanya admin yang dapat melihat daftar akun.';
  end if;

  return query
  select
    u.id,
    u.email::text,
    p.full_name::text,
    p.phone::text,
    coalesce(p.role::text, 'user'),
    u.created_at,
    u.last_sign_in_at,
    (select count(*) from auth.sessions s where s.user_id = u.id)::bigint as active_sessions,
    (u.deleted_at is null and (u.banned_until is null or u.banned_until < now()) and p.id is not null) as can_login
  from auth.users u
  left join public.profiles p on p.id = u.id
  order by u.created_at desc;
end;
$$;

-- 4. Ganti password klien + cabut semua sesi aktif klien tersebut agar otomatis logout
create or replace function public.admin_reset_client_password(target_user_id uuid, new_password text)
returns void
language plpgsql
security definer
set search_path = public, auth, extensions
as $$
begin
  if not public.is_admin_or_above() then
    raise exception 'Akses ditolak: hanya admin yang dapat mengganti password akun.';
  end if;

  if new_password is null or length(new_password) < 6 then
    raise exception 'Password baru minimal 6 karakter.';
  end if;

  update auth.users
  set
    encrypted_password = extensions.crypt(new_password, extensions.gen_salt('bf')),
    updated_at = now()
  where id = target_user_id;

  if not found then
    raise exception 'Akun tidak ditemukan.';
  end if;

  -- Hapus seluruh sesi aktif di Supabase Auth dan tandai waktu pencabutan sesi
  delete from auth.sessions where user_id = target_user_id;
  update public.profiles set session_revoked_at = now() where id = target_user_id;
end;
$$;

-- 5. Hapus permanen akun klien + seluruh sesi, identitas, profil, dan data terkait
create or replace function public.admin_delete_client_account(target_user_id uuid)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not public.is_admin_or_above() then
    raise exception 'Akses ditolak: hanya admin yang dapat menghapus akun.';
  end if;

  if target_user_id = auth.uid() then
    raise exception 'Tidak dapat menghapus akun admin yang sedang digunakan.';
  end if;

  delete from public.client_transactions where user_id = target_user_id;
  delete from public.client_projects where user_id = target_user_id;
  delete from public.leads where user_id = target_user_id;
  delete from public.profiles where id = target_user_id;

  delete from auth.sessions where user_id = target_user_id;
  delete from auth.identities where user_id = target_user_id;
  delete from auth.users where id = target_user_id;

  if not found then
    raise exception 'Akun tidak ditemukan atau sudah terhapus.';
  end if;
end;
$$;
