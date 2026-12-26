-- Pastikan seluruh proyek di tabel projects menggunakan cover_path sesuai tipe modelnya
update public.projects
set cover_path = '/images/services/kitchen-set.jpg', updated_at = now()
where title ilike '%warm%kitchen%';

update public.projects
set cover_path = '/images/services/tv-backdrop.jpg', updated_at = now()
where title ilike '%contemporary living%';

update public.projects
set cover_path = '/images/services/bedroom-set.jpg', updated_at = now()
where title ilike '%bedroom%';

update public.projects
set cover_path = '/images/services/custom-furniture.jpg', updated_at = now()
where title ilike '%wood%' or title ilike '%furniture%';

update public.projects
set cover_path = 'https://images.unsplash.com/photo-1556912173-46c336c7fd55?auto=format&fit=crop&w=1400&q=85', updated_at = now()
where title ilike '%natural kitchen%';

update public.projects
set cover_path = 'https://images.unsplash.com/photo-1600566753190-17f0baa2a6c3?auto=format&fit=crop&w=1400&q=85', updated_at = now()
where title ilike '%soft contemporary%';
