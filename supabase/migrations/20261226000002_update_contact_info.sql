-- Update kontak resmi Cahaya Interior pada site_settings
insert into public.site_settings (key, value)
values
  ('whatsapp_number', '"081319985708"'::jsonb),
  ('email', '"cahayainterior356@gmail.com"'::jsonb)
on conflict (key) do update
set value = excluded.value,
    updated_at = now();
