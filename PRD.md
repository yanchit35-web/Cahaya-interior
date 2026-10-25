# PRD — Website Cahaya Interior (Astro + Supabase + CMS Admin, Vercel)

| | |
|---|---|
| **Produk** | Website company profile & media pemasaran digital Cahaya Interior |
| **Versi dokumen** | 1.0 (Draft) |
| **Tanggal** | 24 Oktober 2026 |
| **Pemilik produk** | Pemilik/Manajer Cahaya Interior |
| **Pengembang** | Suryana (Skripsi Sistem Informasi, Universitas Pamulang — Kampus Serang) |
| **Stack** | Astro (Vercel) · Supabase (Postgres, Auth, Storage, Edge Functions) |
| **Dokumen terkait** | `Design.md`, `arsitektur.md` |

---

## 1. Latar Belakang

Cahaya Interior (berdiri 2012, Serang, Banten) saat ini memasarkan jasanya lewat Instagram, WhatsApp Business, dan mulut ke mulut. Portofolio tersebar tanpa kategori, informasi layanan/proses tidak terpusat, dan konsultasi awal via WhatsApp tidak terdokumentasi sehingga berpotensi kehilangan calon klien.

Prototype statis HTML/CSS/JS sudah ada (7 halaman, desain "premium interior studio"). Namun seluruh konten masih *hard-coded* sehingga pemilik tidak bisa memperbarui portofolio, testimoni, atau kontak tanpa mengedit kode.

**Produk ini** memindahkan prototype tersebut ke arsitektur modern: **frontend Astro di Vercel** (tampilan identik dengan prototype) dan **backend serverless Supabase + CMS admin** agar seluruh konten dapat dikelola mandiri oleh pemilik.

## 2. Tujuan

| # | Tujuan | Indikator keberhasilan |
|---|---|---|
| G1 | Mempertahankan 100% tampilan & interaksi prototype HTML | Visual diff lolos review pemilik; tidak ada perubahan layout yang tidak disetujui |
| G2 | Pemilik dapat mengelola semua konten tanpa developer | Tambah proyek portofolio baru < 5 menit dari login hingga tayang |
| G3 | Menangkap dan mendokumentasikan calon klien (lead) | 100% pengiriman formulir tersimpan di database **dan** diteruskan ke WhatsApp |
| G4 | Website cepat & SEO-friendly | Lighthouse ≥ 90 (Performance, SEO, Best Practices, Accessibility) pada mobile |
| G5 | Mendukung evaluasi skripsi | Data konversi (formulir terkirim, klik WhatsApp, interaksi portofolio) terekam; usability siap diuji dengan SUS (5–8 responden) |

### Non-Goals (di luar cakupan)
- E-commerce, keranjang, dan pembayaran online (sesuai batasan penelitian).
- Pengukuran dampak penjualan/pendapatan.
- Blog/artikel penuh (digantikan halaman **Proses**), kecuali dijadwalkan pada fase berikutnya.
- Aplikasi mobile native.

## 3. Pengguna

| Persona | Deskripsi | Kebutuhan utama |
|---|---|---|
| **Calon Klien** (pengunjung publik) | Pemilik rumah/bisnis di Serang & sekitarnya, mencari jasa kitchen set, bedroom set, dll. | Melihat portofolio berkategori, memahami layanan & alur kerja, menghubungi dengan mudah (WhatsApp/formulir) |
| **Admin / Pemilik** | Pemilik atau staf Cahaya Interior | Memperbarui konten, melihat & menindaklanjuti lead, tanpa keahlian teknis |
| **Super Admin / Developer** | Pengembang | Mengelola pengguna, konfigurasi, deploy, backup |

## 4. Ruang Lingkup Fitur

### 4.1 Website Publik (Astro)

Semua halaman mengikuti prototype yang ada (lihat `Design.md`).

| Halaman | URL | Konten dinamis dari CMS |
|---|---|---|
| Beranda | `/` | Hero (judul, subjudul, gambar, CTA), statistik, keunggulan, ringkasan layanan, 4 proyek unggulan, CTA band |
| Tentang Kami | `/tentang` | Profil, visi, misi, nilai ("Mengapa Kami"), foto, profil tim |
| Layanan | `/layanan` (+ anchor `#kitchen`, `#bedroom`, `#tv`, `#partisi`, `#kanopi`, `#custom`) | Daftar layanan: judul, deskripsi, gambar, urutan |
| Portofolio | `/portofolio` | Proyek + kategori, filter, lightbox |
| Proses | `/proses` | Langkah-langkah kerja (ikon, judul, deskripsi, urutan) |
| Testimoni | `/testimoni` | Ulasan klien, rating, ringkasan rating |
| Kontak | `/kontak` | Info kontak, jam operasional, peta, formulir konsultasi |
| 404 | `/404` | Halaman tidak ditemukan bergaya sama |

**Fitur lintas halaman** (dipertahankan dari prototype): preloader, noise overlay, header transparan → solid saat scroll, dark/light mode, menu mobile, animasi *reveal* on scroll, counter statistik, tombol WhatsApp melayang, tombol back-to-top, footer.

### 4.2 CMS Admin (Astro `/admin` + Supabase)

Panel admin dibangun sebagai bagian aplikasi Astro (rute `/admin`, SSR) dengan Supabase Auth, Database, dan Storage. Karena tidak memakai CMS siap pakai, antarmuka admin dibuat khusus dan sederhana (Bahasa Indonesia).

| Modul | Kemampuan |
|---|---|
| **Autentikasi** | Login email+password via Supabase Auth, reset password, MFA (opsional), peran (Super Admin, Admin, Editor) lewat tabel `profiles` + Row Level Security |
| **Dashboard** | Jumlah lead baru, lead per layanan, proyek terbaru, shortcut tambah konten |
| **Pengaturan Situs** | Nama brand, tagline, logo, favicon, nomor WhatsApp, email, alamat, jam operasional, embed Google Maps, URL sosial media, meta SEO default, kode analytics |
| **Beranda** | Hero (teks, gambar, CTA), statistik (label, angka), keunggulan (ikon, judul, deskripsi), pilihan proyek unggulan, CTA band |
| **Halaman Tentang** | Profil (rich text), foto, visi, misi (daftar), nilai/keunggulan |
| **Layanan** | CRUD: judul, slug, ikon, deskripsi singkat/panjang, gambar, urutan, status |
| **Portofolio** | CRUD proyek: judul, kategori, layanan terkait, deskripsi, lokasi, tahun, galeri multi-gambar, gambar sampul, flag *featured*, urutan, status draft/publish; CRUD kategori |
| **Proses** | CRUD langkah: nomor/urutan, ikon, judul, deskripsi |
| **Testimoni** | CRUD: nama, label proyek, isi, rating 1–5, foto (opsional), status |
| **Tim** | CRUD anggota: nama, jabatan, foto, bio, urutan |
| **Lead / Konsultasi** | Daftar masuk dari formulir, status (Baru → Dihubungi → Survey → Deal → Batal), catatan internal, filter & ekspor CSV, notifikasi email |
| **Media Library** | Unggah, kompres otomatis ke WebP, alt text |
| **SEO per konten** | Meta title, description, gambar OG |
| **Publikasi** | Tombol *Publish* memicu rebuild frontend (webhook) dengan indikator status |
| **Log Aktivitas** | Siapa mengubah apa dan kapan |

## 5. Kebutuhan Fungsional (ringkas)

| ID | Kebutuhan | Prioritas |
|---|---|---|
| FR-01 | Semua teks, gambar, dan daftar pada 7 halaman dapat diubah melalui CMS | Must |
| FR-02 | Portofolio dapat difilter per kategori tanpa reload halaman | Must |
| FR-03 | Gambar portofolio dapat dibuka pada lightbox, ditutup via tombol, klik latar, dan tombol `Esc` | Must |
| FR-04 | Formulir konsultasi memanggil Supabase Edge Function yang menyimpan data ke database, mengirim email notifikasi ke admin, lalu mengarahkan pengunjung ke WhatsApp dengan pesan terisi otomatis | Must |
| FR-05 | Validasi formulir sisi klien & server; perlindungan spam (honeypot + rate limit + Cloudflare Turnstile) | Must |
| FR-06 | Dark/light mode tersimpan di `localStorage` dan mengikuti preferensi sistem saat pertama kali | Should |
| FR-07 | Konten berstatus *draft* tidak pernah tampil di publik | Must |
| FR-08 | Perubahan konten di CMS tampil di website publik maksimal ±3 menit setelah *Publish* | Should |
| FR-09 | Counter statistik beranimasi saat masuk viewport; nilai berasal dari CMS | Should |
| FR-10 | SEO: title/description unik per halaman, Open Graph, sitemap.xml, robots.txt, structured data `LocalBusiness` | Must |
| FR-11 | Pencatatan event analytics: klik WhatsApp, submit formulir, buka lightbox, gunakan filter | Should |
| FR-12 | Admin dapat mengekspor lead ke CSV | Should |
| FR-13 | Halaman detail proyek (`/portofolio/{slug}`) dengan galeri — *fase 2* | Could |
| FR-14 | Multi-bahasa (ID/EN) — *fase 2* | Could |

## 6. Kebutuhan Non-Fungsional

| Kategori | Target |
|---|---|
| **Performa** | LCP < 2,5 dtk (4G); gambar WebP/AVIF responsif (`srcset`), *lazy loading*, font `display=swap` |
| **Responsif** | Mobile-first; diuji pada lebar 360, 768, 1024, 1440 px |
| **Aksesibilitas** | Kontras WCAG AA, `alt` pada semua gambar, navigasi keyboard, label formulir, `prefers-reduced-motion` dihormati |
| **Keamanan** | HTTPS, CSRF, validasi input, rate limiting, password hash (bcrypt/argon2), role-based access, header keamanan (CSP, HSTS) |
| **Privasi** | Data lead hanya diakses admin; pemberitahuan penggunaan data pada formulir |
| **Ketersediaan** | Frontend statis (tetap tampil walau backend down); backup database harian |
| **Pemeliharaan** | Kode terdokumentasi, `.env` terpisah, migrasi & seeder, CI sederhana |
| **Kompatibilitas** | Chrome, Safari, Firefox, Edge (2 versi terakhir), iOS Safari, Android Chrome |

## 7. Alur Pengguna Utama

**Calon klien → konsultasi**
1. Masuk Beranda → melihat hero & statistik.
2. Klik *Lihat Portofolio* → memfilter kategori → membuka lightbox.
3. Klik *Konsultasi Gratis* → mengisi formulir → *Kirim ke WhatsApp*.
4. Data tersimpan di CMS, admin menerima email, pengunjung diarahkan ke WhatsApp dengan pesan terisi.

**Admin → publikasi proyek**
1. Login `/admin` → Portofolio → *Tambah*.
2. Isi judul, kategori, unggah gambar → *Publish*.
3. Sistem memicu rebuild → proyek tampil di website.

## 8. Temuan pada Prototype yang Perlu Diputuskan

| # | Temuan | Rekomendasi |
|---|---|---|
| 1 | `css/style.css` dan `js/main.js` **tidak ikut terunggah** — token warna/ukuran pada `Design.md` masih berupa perkiraan | Kirim kedua file agar token & perilaku JS diekstrak persis |
| 2 | Statistik "12 tahun pengalaman", sementara proposal menyebut berdiri sejak 2012 (±14 tahun pada 2026) | Konfirmasi angka; jadikan terhitung otomatis dari tahun berdiri |
| 3 | Halaman Proses punya **6** langkah (Konsultasi, Survey, Desain, RAB, Produksi, Instalasi); proposal menyebut **5** (Konsultasi, Perencanaan, Desain 3D, Produksi, Serah Terima) | Tentukan versi final; CMS mendukung jumlah langkah bebas |
| 4 | Label formulir **"Budget"** dipakai untuk `textarea` pesan (`id="message"`) | Pisahkan menjadi field *Perkiraan Budget* (select) dan *Pesan/Kebutuhan* |
| 5 | Testimoni, nama klien, dan angka (150 proyek, 98% puas) masih contoh | Ganti dengan data asli dari pemilik sebelum rilis |
| 6 | Nomor WhatsApp `6280000000000`, email, dan peta masih placeholder | Isi lewat Pengaturan Situs |
| 7 | Gambar masih dari Unsplash | Ganti dengan foto proyek asli (hak cipta & kredibilitas) |
| 8 | Proposal menyebut fitur **Profil Tim**, tetapi prototype belum memilikinya | Tambahkan section tim di halaman Tentang |
| 9 | Tautan `index.html`, `tentang.html`, dll. | Diganti menjadi URL bersih (`/tentang`) + redirect 301 dari URL lama |

## 9. Metrik & Evaluasi (selaras skripsi)

- **Usability:** System Usability Scale pada 5–8 calon klien.
- **Interaksi pemasaran awal (uji coba 2–4 minggu):** jumlah formulir terkirim, klik WhatsApp, keterlibatan pada seksi portofolio (filter & lightbox).
- **Teknis:** skor Lighthouse, Core Web Vitals.

## 10. Rencana Rilis

| Fase | Isi | Estimasi |
|---|---|---|
| **M0 — Persiapan** | Ekstraksi CSS/JS, finalisasi konten & aset asli, keputusan temuan §8 | 1 minggu |
| **M1 — Fondasi** | Setup Supabase (skema, RLS, auth, storage), Astro + layout & komponen global, deploy Vercel | 2 minggu |
| **M2 — Konten** | Modul & halaman: Beranda, Tentang, Layanan, Proses, Testimoni | 2 minggu |
| **M3 — Portofolio & Lead** | Portofolio (filter, lightbox), formulir, lead management, email, anti-spam | 2 minggu |
| **M4 — Kualitas** | SEO, analytics, performa, aksesibilitas, UAT dengan pemilik | 1 minggu |
| **M5 — Rilis & Evaluasi** | Deploy produksi, pelatihan admin, uji coba terbatas & SUS | 2–4 minggu |

## 11. Risiko

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Aset foto asli belum tersedia | Tampilan kurang kredibel | Pakai placeholder bertanda jelas; jadwalkan sesi foto/pengumpulan dari Instagram |
| Pemilik kesulitan memakai CMS | Konten tidak diperbarui | UI admin sederhana (Bahasa Indonesia), video/panduan singkat, pelatihan |
| Batas paket gratis Supabase/Vercel (project *pause* bila tidak aktif, bandwidth, tanpa image transformation) | Situs/CMS terhenti atau lambat | Frontend statis tetap tampil; aktifkan keep-alive/upgrade Pro bila perlu; resize gambar ke WebP saat unggah |
| Admin dibuat custom (bukan CMS siap pakai) | Waktu pengembangan CMS lebih lama | Batasi modul pada §4.2, gunakan komponen UI siap pakai, bangun bertahap per modul |
| Spam formulir | Lead tidak valid | Honeypot, rate limit, Turnstile |
| Perubahan scope di tengah skripsi | Jadwal mundur | Kunci scope M1–M5; fase 2 untuk fitur *Could* |

## 12. Kriteria Penerimaan (Definition of Done)

- [ ] Tampilan setiap halaman lolos perbandingan visual dengan prototype pada 4 breakpoint.
- [ ] Seluruh konten pada §4.1 dapat diubah dari CMS.
- [ ] Formulir tersimpan di database, email terkirim, redirect WhatsApp berfungsi.
- [ ] Lighthouse mobile ≥ 90 pada semua halaman utama.
- [ ] Tidak ada link/gambar rusak; sitemap & robots tersedia.
- [ ] Admin telah menerima pelatihan dan dokumen panduan singkat.
