-- Add 'user' role to public.user_role enum (must be in its own migration transaction)
alter type public.user_role add value if not exists 'user';
