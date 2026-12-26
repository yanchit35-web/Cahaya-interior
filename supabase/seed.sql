-- ============================================================
-- seed.sql — Data awal dari prototype HTML Cahaya Interior
-- Jalankan SETELAH semua migration berhasil
-- ============================================================

-- ─────────────────────────────────────────
-- SITE SETTINGS
-- ─────────────────────────────────────────
insert into public.site_settings (key, value) values
('brand_name',         '"Cahaya Interior"'),
('tagline',            '"Premium Interior Studio"'),
('logo_path',          'null'),
('favicon_path',       'null'),
('whatsapp_number',    '"081319985708"'),
('email',              '"cahayainterior356@gmail.com"'),
('address',            '"Serang, Banten"'),
('hours',              '"Senin–Sabtu · 08.00–17.00"'),
('google_maps_embed',  'null'),
('social_instagram',   'null'),
('social_facebook',    'null'),
('seo_default_title',  '"Cahaya Interior — Premium Interior Studio"'),
('seo_default_description', '"Cahaya Interior — desain interior, kitchen set, bedroom set, TV backdrop, partisi, kanopi dan custom furniture."'),
('analytics_code',     'null')
on conflict(key) do update set value = excluded.value;

-- ─────────────────────────────────────────
-- PAGES (SEO per halaman)
-- ─────────────────────────────────────────
insert into public.pages (key, seo_title, seo_description) values
('home',         'Cahaya Interior — Premium Interior Studio',  'Cahaya Interior — desain interior, kitchen set, bedroom set, TV backdrop, partisi, kanopi dan custom furniture.'),
('about',        'Tentang Kami | Cahaya Interior',              'Cahaya Interior — interior dan custom furniture profesional.'),
('services',     'Layanan | Cahaya Interior',                   'Cahaya Interior — interior dan custom furniture profesional.'),
('portfolio',    'Portofolio | Cahaya Interior',                'Cahaya Interior — interior dan custom furniture profesional.'),
('process',      'Proses | Cahaya Interior',                    'Cahaya Interior — interior dan custom furniture profesional.'),
('testimonials', 'Testimoni | Cahaya Interior',                 'Cahaya Interior — interior dan custom furniture profesional.'),
('contact',      'Kontak | Cahaya Interior',                    'Cahaya Interior — interior dan custom furniture profesional.')
on conflict(key) do update set
  seo_title = excluded.seo_title,
  seo_description = excluded.seo_description;

-- ─────────────────────────────────────────
-- PAGE SECTIONS — Beranda
-- ─────────────────────────────────────────
insert into public.page_sections (page_key, key, content, sort) values
('home', 'hero', '{
  "bg_url": "https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=2200&q=90",
  "eyebrow": "PREMIUM INTERIOR STUDIO",
  "title_line1": "Ruang indah,",
  "title_em": "hidup lebih berarti.",
  "copy": "Menciptakan interior yang elegan, fungsional, dan personal melalui desain custom serta pengerjaan yang detail.",
  "cta_primary_text": "Lihat Portofolio",
  "cta_primary_href": "/portofolio",
  "cta_secondary_text": "Konsultasi Gratis",
  "cta_secondary_href": "/kontak",
  "orbit_text": "DESIGN · DETAIL · QUALITY ·"
}', 1),

('home', 'stats', '{
  "items": [
    {"label": "Tahun pengalaman", "value": 12},
    {"label": "Proyek selesai",   "value": 150},
    {"label": "Klien puas",       "value": 98},
    {"label": "Konsep eksklusif", "value": 30}
  ]
}', 2),

('home', 'features', '{
  "eyebrow": "KEUNGGULAN",
  "title_line1": "Kami tidak sekadar",
  "title_em": "membuat furniture.",
  "subtitle": "Setiap ruang dirancang untuk menyatukan estetika, fungsi, kenyamanan, dan karakter pemiliknya.",
  "items": [
    {"number": "01", "icon": "ri-pencil-ruler-2-line", "title": "Desain Custom",         "desc": "Konsep disesuaikan dengan ukuran, gaya, kebutuhan dan karakter ruang Anda."},
    {"number": "02", "icon": "ri-award-line",           "title": "Material Berkualitas",  "desc": "Pemilihan material dan finishing dilakukan dengan perhatian pada detail."},
    {"number": "03", "icon": "ri-team-line",            "title": "Tim Profesional",       "desc": "Dari konsultasi hingga instalasi, setiap tahapan ditangani secara terarah."},
    {"number": "04", "icon": "ri-customer-service-2-line","title": "Pelayanan Personal", "desc": "Komunikasi transparan dan pendampingan selama proses pengerjaan."}
  ]
}', 3),

('home', 'cta', '{
  "eyebrow": "START A PROJECT",
  "title_line1": "Wujudkan ruang",
  "title_em": "impian Anda.",
  "button_href": "/kontak"
}', 4),

-- PAGE SECTIONS — Tentang
('about', 'profile', '{
  "eyebrow": "PROFIL",
  "image_url": "https://images.unsplash.com/photo-1600607688969-a5bfcd646154?auto=format&fit=crop&w=1200&q=85",
  "image_alt": "Studio Cahaya Interior",
  "title_line1": "Ruang yang dirancang",
  "title_em": "untuk kehidupan nyata.",
  "paragraphs": [
    "Cahaya Interior hadir untuk membantu pemilik rumah dan bisnis mendapatkan ruang yang nyaman, indah, dan sesuai kebutuhan. Kami menggabungkan desain, material, craftsmanship, dan pelayanan dalam satu proses yang terarah.",
    "Mulai dari konsultasi, survey, desain, RAB, produksi hingga instalasi, kami mendampingi proyek secara menyeluruh."
  ]
}', 1),

('about', 'vision', '{
  "vision": "Menjadi partner interior yang dipercaya karena kualitas dan detail.",
  "mission": [
    "Menghasilkan desain yang fungsional dan berkarakter.",
    "Menggunakan material dan proses yang berkualitas.",
    "Memberikan pengalaman konsultasi yang transparan.",
    "Menjaga kualitas pengerjaan hingga instalasi."
  ]
}', 2),

('about', 'values', '{
  "eyebrow": "MENGAPA KAMI",
  "title_line1": "Detail kecil membuat",
  "title_em": "perbedaan besar.",
  "items": [
    {"number": "01", "title": "Personal",          "desc": "Setiap desain dibuat berdasarkan kebutuhan klien."},
    {"number": "02", "title": "Terukur",            "desc": "Proses survey dan RAB membantu proyek tetap terarah."},
    {"number": "03", "title": "Rapi",               "desc": "Finishing dan instalasi menjadi bagian penting dari kualitas."},
    {"number": "04", "title": "Berorientasi hasil", "desc": "Ruang harus terlihat baik sekaligus nyaman digunakan."}
  ]
}', 3)

on conflict(page_key, key) do update set content = excluded.content;

-- ─────────────────────────────────────────
-- SERVICES (6 layanan)
-- ─────────────────────────────────────────
insert into public.services (slug, icon, title, summary, description, image_path, sort) values
('kitchen',  'ri-home-4-line',       'Kitchen Set',       'Dapur custom modern dan fungsional.',              'Dapur custom yang mengutamakan alur kerja, penyimpanan, estetika, dan ketahanan.',                                    'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=1400&q=85', 1),
('bedroom',  'ri-hotel-bed-line',    'Bedroom Set',       'Kamar nyaman dengan furniture terintegrasi.',      'Wardrobe, bed backdrop, meja dan storage yang menyatu dengan karakter kamar.',                                      'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=1400&q=85', 2),
('tv',       'ri-tv-2-line',         'TV Backdrop',       'Focal point ruang keluarga yang elegan.',          'Focal point ruang keluarga dengan komposisi panel, storage, lighting, dan material pilihan.',                       'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1400&q=85', 3),
('partisi',  'ri-layout-grid-line',  'Partisi',           'Pembatas ruang yang estetik dan fungsional.',      'Membagi ruang tanpa mengorbankan cahaya, sirkulasi, dan estetika.',                                                  'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?auto=format&fit=crop&w=1400&q=85', 4),
('kanopi',   'ri-building-2-line',   'Kanopi',            'Solusi eksterior yang kuat dan modern.',           'Solusi pelindung eksterior yang dirancang agar kuat sekaligus menyatu dengan bangunan.',                           'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?auto=format&fit=crop&w=1400&q=85', 5),
('custom',   'ri-hammer-line',       'Custom Furniture',  'Furniture dibuat sesuai ruang dan kebutuhan.',    'Furniture custom berdasarkan ukuran ruang, kebutuhan penyimpanan, dan gaya interior.',                              'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=1400&q=85', 6)
on conflict(slug) do update set
  icon = excluded.icon, title = excluded.title, summary = excluded.summary,
  description = excluded.description, image_path = excluded.image_path, sort = excluded.sort;

-- ─────────────────────────────────────────
-- PROJECT CATEGORIES (4 kategori)
-- ─────────────────────────────────────────
insert into public.project_categories (slug, name, sort) values
('kitchen',   'Kitchen',     1),
('bedroom',   'Bedroom',     2),
('living',    'Living Room', 3),
('furniture', 'Furniture',   4)
on conflict(slug) do update set name = excluded.name, sort = excluded.sort;

-- ─────────────────────────────────────────
-- PROJECTS (6 proyek contoh dari prototype)
-- ─────────────────────────────────────────
with cats as (
  select id, slug from public.project_categories
),
svcs as (
  select id, slug from public.services
)
insert into public.projects (slug, title, category_id, service_id, summary, location, year, cover_path, cover_alt, is_featured, is_tall, sort, status, published_at)
values
(
  'warm-modern-kitchen',
  'Warm Modern Kitchen',
  (select id from cats where slug='kitchen'),
  (select id from svcs where slug='kitchen'),
  'Dapur modern dengan nuansa hangat, storage optimal, dan material premium.',
  'Serang',
  2025,
  'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=1400&q=85',
  'Warm Modern Kitchen',
  true, true, 1, 'published', now()
),
(
  'contemporary-living',
  'Contemporary Living',
  (select id from cats where slug='living'),
  null,
  'Ruang tamu kontemporer dengan tv backdrop dan partisi ruang estetik.',
  'Cilegon',
  2025,
  'https://images.unsplash.com/photo-1600566753190-17f0baa2a6c3?auto=format&fit=crop&w=1400&q=85',
  'Contemporary Living',
  true, false, 2, 'published', now()
),
(
  'quiet-minimal-bedroom',
  'Quiet Minimal Bedroom',
  (select id from cats where slug='bedroom'),
  (select id from svcs where slug='bedroom'),
  'Kamar tidur minimalis dengan wardrobe built-in dan headboard yang elegan.',
  'Serang',
  2026,
  'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=1400&q=85',
  'Quiet Minimal Bedroom',
  true, false, 3, 'published', now()
),
(
  'natural-wood-detail',
  'Natural Wood Detail',
  (select id from cats where slug='furniture'),
  (select id from svcs where slug='custom'),
  'Furniture custom berbahan kayu natural dengan detail craftsmanship tinggi.',
  'Pandeglang',
  2026,
  'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1400&q=85',
  'Natural Wood Detail',
  true, false, 4, 'published', now()
),
(
  'natural-kitchen',
  'Natural Kitchen',
  (select id from cats where slug='kitchen'),
  (select id from svcs where slug='kitchen'),
  'Dapur bernuansa natural dengan sentuhan material kayu dan granit.',
  'Serang',
  2025,
  'https://images.unsplash.com/photo-1600607688969-a5bfcd646154?auto=format&fit=crop&w=1400&q=85',
  'Natural Kitchen',
  false, false, 5, 'published', now()
),
(
  'soft-contemporary',
  'Soft Contemporary',
  (select id from cats where slug='living'),
  null,
  'Ruang keluarga bergaya soft contemporary dengan pilihan warna netral.',
  'Serang',
  2026,
  'https://images.unsplash.com/photo-1600210491892-03d54c0aaf87?auto=format&fit=crop&w=1400&q=85',
  'Soft Contemporary',
  false, false, 6, 'published', now()
)
on conflict(slug) do update set
  title = excluded.title, is_featured = excluded.is_featured,
  status = excluded.status, published_at = excluded.published_at;

-- ─────────────────────────────────────────
-- PROCESS STEPS (6 langkah)
-- ─────────────────────────────────────────
insert into public.process_steps (icon, title, description, sort) values
('ri-chat-3-line',        'Konsultasi', 'Kami memahami kebutuhan, gaya, ruang, target waktu, dan budget proyek.',              1),
('ri-map-pin-2-line',     'Survey',     'Pengukuran dan pengecekan kondisi ruang dilakukan agar desain dapat dibuat secara akurat.', 2),
('ri-pencil-ruler-2-line','Desain',     'Konsep visual, layout, material, warna dan detail furniture dikembangkan bersama klien.', 3),
('ri-file-list-3-line',   'RAB',        'Rencana anggaran disusun agar ruang lingkup pekerjaan dan biaya dapat dipahami dengan jelas.', 4),
('ri-hammer-line',        'Produksi',   'Furniture diproduksi dan dipantau berdasarkan desain serta spesifikasi yang disepakati.', 5),
('ri-home-smile-line',    'Instalasi',  'Tim melakukan pengiriman, pemasangan, finishing dan pengecekan akhir di lokasi.',     6)
on conflict do nothing;

-- ─────────────────────────────────────────
-- TESTIMONIALS (3 contoh)
-- ─────────────────────────────────────────
insert into public.testimonials (name, project_label, content, rating, sort) values
('Andi Pratama', 'Residential Project',  '"Hasilnya sangat sesuai dengan konsep yang kami inginkan. Tim komunikatif dan pengerjaannya rapi."', 5, 1),
('Rina',         'Kitchen Set Project',  '"Kitchen set terlihat premium dan prosesnya jelas dari awal sampai pemasangan."',                    5, 2),
('Dimas',        'Custom Furniture',     '"Desainnya modern, detailnya bagus, dan hasil akhir sangat memuaskan."',                             5, 3)
on conflict do nothing;
