-- Menambahkan kolom maps_url (Sharlok Google Maps) pada tabel leads
-- serta menyinkronkan alamat lengkap, no. telepon, nama penerima, dan sharlok otomatis ke client_projects.

alter table public.leads
  add column if not exists maps_url text;

create or replace function public.sync_lead_to_client_project()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_stage text;
  v_pct int;
  v_est numeric;
  v_addr text;
  v_maps text;
begin
  if new.user_id is null then
    return new;
  end if;

  if new.status in ('survey', 'deal') then
    v_stage := case when new.status = 'deal' then 'desain_3d' else 'survei' end;
    v_pct := case when new.status = 'deal' then 35 else 20 end;
    v_est := coalesce(new.estimasi_max, new.estimasi_min);
    v_addr := nullif(trim(new.location), '');
    v_maps := nullif(trim(new.maps_url), '');

    if not exists (select 1 from public.client_projects where lead_id = new.id) then
      insert into public.client_projects (
        user_id,
        lead_id,
        judul_proyek,
        jenis_layanan,
        lokasi,
        alamat_penerima,
        alamat_telepon,
        alamat_kirim,
        alamat_maps_url,
        alamat_status,
        ongkos_kirim,
        tahap_pengerjaan,
        persentase_progres,
        catatan_progres,
        estimasi_awal
      ) values (
        new.user_id,
        new.id,
        coalesce(nullif(trim(new.service_raw), ''), 'Proyek Interior') || ' — ' || coalesce(v_addr, new.name),
        coalesce(nullif(trim(new.service_raw), ''), 'Custom Interior'),
        v_addr,
        new.name,
        new.phone,
        v_addr,
        v_maps,
        case when v_addr is not null or v_maps is not null then 'terverifikasi' else 'belum_diisi' end,
        coalesce(new.ongkos_kirim, 0),
        v_stage,
        v_pct,
        case when new.status = 'deal'
          then 'Proyek disepakati, masuk tahap penyusunan Desain 3D & RAB final.'
          else 'Jadwal survei lokasi & pengukuran presisi sedang diproses.'
        end,
        v_est
      );
    end if;
  end if;

  return new;
end;
$$;

-- Backfill alamat kirim otomatis untuk proyek yang sudah ada dari data leads atau kolom lokasi
update public.client_projects cp
set
  alamat_penerima = coalesce(nullif(trim(cp.alamat_penerima), ''), l.name, p.full_name),
  alamat_telepon  = coalesce(nullif(trim(cp.alamat_telepon), ''), l.phone, p.phone),
  alamat_kirim    = coalesce(nullif(trim(cp.alamat_kirim), ''), nullif(trim(l.location), ''), nullif(trim(cp.lokasi), '')),
  alamat_maps_url = coalesce(nullif(trim(cp.alamat_maps_url), ''), nullif(trim(l.maps_url), '')),
  alamat_status   = case
    when coalesce(nullif(trim(cp.alamat_kirim), ''), nullif(trim(l.location), ''), nullif(trim(cp.lokasi), '')) is not null
      or coalesce(nullif(trim(cp.alamat_maps_url), ''), nullif(trim(l.maps_url), '')) is not null
    then case when cp.alamat_status = 'belum_diisi' then 'terverifikasi' else cp.alamat_status end
    else cp.alamat_status
  end
from public.profiles p
left join lateral (
  select l2.name, l2.phone, l2.location, l2.maps_url
  from public.leads l2
  where l2.user_id = p.id
  order by l2.created_at desc
  limit 1
) l on true
where cp.user_id = p.id
  and (cp.alamat_kirim is null or trim(cp.alamat_kirim) = '');
