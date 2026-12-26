-- ============================================================
-- 20261226000011_client_payment_and_progress_sync.sql
-- 1. Izinkan user mengajukan konfirmasi pembayaran (client_transactions INSERT)
-- 2. Izinkan user upload bukti transfer ke folder payments/<uid>/ di bucket media
-- 3. Sinkronisasi otomatis leads (survey/deal) -> client_projects
-- ============================================================

-- 1. User boleh insert transaksi miliknya dengan status menunggu_verifikasi
drop policy if exists "user ajukan pembayaran sendiri" on public.client_transactions;
create policy "user ajukan pembayaran sendiri"
  on public.client_transactions
  for insert
  to authenticated
  with check (
    auth.uid() = user_id
    and status_pembayaran = 'menunggu_verifikasi'
    and jumlah > 0
    and exists (
      select 1 from public.client_projects cp
      where cp.id = project_id and cp.user_id = auth.uid()
    )
  );

-- 2. User boleh upload bukti pembayaran ke storage media/payments/<uid>/...
drop policy if exists "user upload bukti pembayaran sendiri" on storage.objects;
create policy "user upload bukti pembayaran sendiri"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'media'
    and (storage.foldername(name))[1] = 'payments'
    and (storage.foldername(name))[2] = auth.uid()::text
  );

-- 3. Trigger otomatis: saat lead ber-user_id masuk tahap survey/deal, buat client_projects otomatis
create or replace function public.sync_lead_to_client_project()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_stage text;
  v_pct int;
  v_est numeric;
begin
  if new.user_id is null then
    return new;
  end if;

  if new.status in ('survey', 'deal') then
    v_stage := case when new.status = 'deal' then 'desain_3d' else 'survei' end;
    v_pct := case when new.status = 'deal' then 35 else 20 end;
    v_est := coalesce(new.estimasi_max, new.estimasi_min);

    if not exists (select 1 from public.client_projects where lead_id = new.id) then
      insert into public.client_projects (
        user_id,
        lead_id,
        judul_proyek,
        jenis_layanan,
        lokasi,
        tahap_pengerjaan,
        persentase_progres,
        catatan_progres,
        estimasi_awal
      ) values (
        new.user_id,
        new.id,
        coalesce(nullif(trim(new.service_raw), ''), 'Proyek Interior') || ' — ' || coalesce(nullif(trim(new.location), ''), new.name),
        coalesce(nullif(trim(new.service_raw), ''), 'Custom Interior'),
        new.location,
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

drop trigger if exists trg_sync_lead_to_client_project on public.leads;
create trigger trg_sync_lead_to_client_project
  after insert or update of status on public.leads
  for each row execute function public.sync_lead_to_client_project();
