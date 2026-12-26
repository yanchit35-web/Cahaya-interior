-- Update image_path pada tabel services agar sesuai dengan masing-masing tipe model layanan
update public.services set image_path = '/images/services/kitchen-set.jpg', updated_at = now() where slug = 'kitchen';
update public.services set image_path = '/images/services/bedroom-set.jpg', updated_at = now() where slug = 'bedroom';
update public.services set image_path = '/images/services/tv-backdrop.jpg', updated_at = now() where slug = 'tv';
update public.services set image_path = '/images/services/partisi.jpg', updated_at = now() where slug = 'partisi';
update public.services set image_path = '/images/services/kanopi.jpg', updated_at = now() where slug = 'kanopi';
update public.services set image_path = '/images/services/custom-furniture.jpg', updated_at = now() where slug = 'custom';
