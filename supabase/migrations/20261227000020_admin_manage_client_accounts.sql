-- RPC khusus Admin untuk melihat daftar akun klien (termasuk email),
-- mengganti password akun klien, dan menghapus akun klien dari auth.users.

create or replace function public.admin_list_client_accounts()
returns table (
  id uuid,
  email text,
  full_name text,
  phone text,
  role text,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not public.is_admin() then
    raise exception 'Akses ditolak: hanya admin yang dapat melihat daftar akun.';
  end if;

  return query
  select
    u.id,
    u.email::text,
    p.full_name::text,
    p.phone::text,
    coalesce(p.role, 'user')::text,
    u.created_at
  from auth.users u
  left join public.profiles p on p.id = u.id
  order by u.created_at desc;
end;
$$;

create or replace function public.admin_reset_client_password(target_user_id uuid, new_password text)
returns void
language plpgsql
security definer
set search_path = public, auth, extensions
as $$
begin
  if not public.is_admin() then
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
end;
$$;

create or replace function public.admin_delete_client_account(target_user_id uuid)
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if not public.is_admin() then
    raise exception 'Akses ditolak: hanya admin yang dapat menghapus akun.';
  end if;

  if target_user_id = auth.uid() then
    raise exception 'Tidak dapat menghapus akun admin yang sedang digunakan.';
  end if;

  delete from public.leads where user_id = target_user_id;
  delete from auth.users where id = target_user_id;

  if not found then
    raise exception 'Akun tidak ditemukan.';
  end if;
end;
$$;
