# Cahaya Interior — Premium Interior Architecture & Custom Furniture Platform

Website resmi dan Admin CMS **Cahaya Interior** Serang, Banten. Dibangun menggunakan arsitektur modern **Astro 5 + React + Supabase**, menghadirkan pengalaman visual ultra-premium, performa tinggi, skor SEO optimal, dan dashboard pengelolaan konten terintegrasi secara realtime.

---

## 🌟 Fitur Utama

### 1. Website Publik (Ultra Luxury & Responsive)
- **Desain Mewah:** Palet warna *Obsidian Black (#08080A)*, *Champagne Gold (#D4AF37)*, dan *Warm Amber*, diperkaya efek glassmorphism dan micro-animations.
- **Fluid Responsive Typography:** Menggunakan skala harmonis berbasis CSS `clamp()` yang proporsional di seluruh resolusi layar (Mobile 360px hingga 4K Desktop).
- **Katalog Portofolio & Layanan:** Tampilan proyek interaktif dengan filter kategori dan lightbox gallery.
- **Estimator Interaktif & Booking Konsultasi:** Formulir formulasi proyek yang langsung tersinkronisasi ke database Supabase dan memicu integrasi WhatsApp otomatis.
- **Floating WhatsApp Quick Contact:** Tombol aksi cepat untuk mempermudah prospek terhubung dengan tim Cahaya Interior.

### 2. Admin Content Management System (CMS)
- **Autentikasi & RBAC:** Login aman berbasis Supabase Auth dengan penegakan peran pengguna (*super_admin*, *admin*).
- **Dashboard Statistik (KPIs):** Ringkasan total leads, proyek aktif, testimoni, dan tingkat konversi prospek.
- **Leads & Consultation Manager:** Monitoring prospek masuk dengan filter status, detail modal, dan tombol direct WA responder.
- **Portfolio & Services CRUD:** Pengelolaan portofolio dan layanan secara realtime langsung ke database.
- **Testimonial & Studio Settings:** Manajemen testimoni klien dan konfigurasi kontak / jam operasional studio.
- **Modern UX:** Didukung oleh animasi Skeleton Shimmer saat memuat data dan notifikasi toast elegan via **Sonner**.

### 3. SEO & Performa Unggul
- **Struktur Semantik & Metadata Lengkap:** Open Graph, Twitter Cards, Canonical URL, dan skema JSON-LD (*InteriorDesignStudio*, *LocalBusiness*).
- **Sitemap & Robots Otomatis:** Termasuk file `sitemap.xml` dan `robots.txt` yang siap diindeks mesin pencari.
- **Statically Pre-rendered:** Waktu muat halaman instan dengan Core Web Vitals optimal.

---

## 🛠️ Tech Stack

- **Framework:** [Astro 5](https://astro.build/) (Static Site Generation + Server Islands)
- **UI & Interactivity:** Vanilla CSS, CSS Custom Properties, [React 19](https://react.dev/)
- **Notifikasi:** [Sonner](https://sonner.emilkowal.ski/)
- **Backend & Database:** [Supabase](https://supabase.com/) (PostgreSQL, Supabase Auth, Row Level Security)
- **Deployment Target:** Vercel / Netlify / Node.js Host

---

## 🚀 Panduan Memulai Cepat

### 1. Clone Repository
```bash
git clone https://github.com/yanchit35-hub/Cahaya-interior.git
cd Cahaya-interior
```

### 2. Instalasi Dependensi
```bash
npm install
```

### 3. Konfigurasi Environment Variable
Salin `.env.example` menjadi `.env` dan lengkapi konfigurasi Supabase:
```env
PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
PUBLIC_SUPABASE_ANON_KEY=your-supabase-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-supabase-service-role-key
```

### 4. Jalankan Server Pengembangan
```bash
npm run dev
```
Buka browser di `http://localhost:4321`.

### 5. Build untuk Produksi
```bash
npm run build
npm run preview
```

---

## 📁 Struktur Folder
```text
cahaya-interior/
├── public/                 # Static assets, favicon, robots.txt, sitemap.xml
├── src/
│   ├── components/         # Komponen reusable (Header, Footer, FloatingWA, Toaster, dll)
│   ├── layouts/            # BaseLayout (SEO) & AdminLayout (Auth + CMS)
│   ├── lib/                # Supabase client & utility functions
│   ├── pages/              # Halaman publik & routing Admin CMS (/admin/*)
│   └── styles/             # typography.css, global design system
├── supabase/
│   └── migrations/         # SQL migration files & RLS policies
├── astro.config.mjs        # Konfigurasi Astro
└── package.json
```

---

## 📄 Lisensi
Hak Cipta © 2026 **Cahaya Interior Serang**. All rights reserved.
