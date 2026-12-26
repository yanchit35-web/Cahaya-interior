-- Menambahkan kolom client_design_url dan client_design_name pada tabel leads
-- serta menyinkronkannya otomatis ke client_projects saat proyek dibuat.

alter table public.leads
  add column if not exists client_design_url text,
  add column if not exists client_design_name text;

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
        client_design_url,
        client_design_name,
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
        nullif(trim(new.client_design_url), ''),
        nullif(trim(new.client_design_name), ''),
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
