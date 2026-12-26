-- Memastikan penghapusan akun klien oleh admin membersihkan seluruh sesi, identitas, profil, dan data terkait
-- agar akun yang sudah dihapus tidak bisa login lagi.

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
