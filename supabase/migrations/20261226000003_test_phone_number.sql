-- Update nomor WhatsApp untuk testing ke 083895811375
insert into public.site_settings (key, value)
values ('whatsapp_number', '"083895811375"'::jsonb)
on conflict (key) do update
set value = excluded.value,
    updated_at = now();
