-- Update cover_path dan design_style pada tabel projects agar setiap kartu portofolio
-- menampilkan gambar yang akurat sesuai tipe modelnya
update public.projects set cover_path = '/images/services/kitchen-set.jpg', design_style = 'Modern Minimalis', updated_at = now() where slug = 'warm-kitchen';
update public.projects set cover_path = '/images/services/tv-backdrop.jpg', design_style = 'Kontemporer', updated_at = now() where slug = 'contemporary-living';
update public.projects set cover_path = '/images/services/bedroom-set.jpg', design_style = 'Modern Minimalis', updated_at = now() where slug = 'quiet-bedroom';
update public.projects set cover_path = '/images/services/custom-furniture.jpg', design_style = 'Warm Wood', updated_at = now() where slug = 'natural-wood';
update public.projects set cover_path = '/images/services/partisi.jpg', design_style = 'Warm Wood', updated_at = now() where slug = 'natural-kitchen';
update public.projects set cover_path = '/images/services/kanopi.jpg', design_style = 'Kontemporer', updated_at = now() where slug = 'soft-contemporary';
