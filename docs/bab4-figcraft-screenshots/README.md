# Dokumentasi Screenshot FigCraft — BAB 4 Skripsi

Folder ini digunakan untuk menyimpan hasil ekspor/screenshot desain dari file **`cahaya interior dsain figchart.figcraft`** secara terstruktur untuk kebutuhan penyusunan **BAB 4 (Hasil dan Pembahasan)**.

> Backup file asli sebelum pembaruan tersimpan di: `cahaya interior dsain figchart.figcraft.bak`

## Struktur Folder

| No | Folder | Halaman FigCraft | Jumlah Frame |
| :---: | :--- | :--- | :---: |
| 1 | `01-design-system-tokens/` | `❖ Design System & Tokens` | 1 |
| 2 | `02-public-desktop-1440/` | `🖥 Public Website (Desktop 1440)` | 9 |
| 3 | `03-public-mobile-390/` | `📱 Public Website (Mobile 390)` | 10 |
| 4 | `04-admin-dashboard-cms/` | `⚙ Admin Dashboard CMS` | 12 |
| 5 | `05-prototype-user-flows/` | `⚡ Prototype & User Flows` | 1 |

## Ringkasan Sinkronisasi Perubahan Proyek ke FigCraft

Perubahan antarmuka terbaru yang telah disinkronkan antara kode proyek dan dokumentasi ini:

1. **Header — Tombol Autentikasi**: Pill **`Login / Daftar`** dengan tema glass/gold.
2. **Header — Tombol CTA**: Pill emas **`Konsultasi ↗`** dengan animasi kilau (`ctaShimmer`), efek hover lift, dan ikon panah SVG inline.
3. **Header — Theme Toggle (`#themeToggle`)**: Ikon bulan/matahari SVG inline yang otomatis berganti mengikuti mode terang/gelap.
4. **Header — Menu Mobile (`#menuToggle`)**: Ikon hamburger menu SVG inline.
5. **CTA Band — Tombol Utama**: Diubah dari lingkaran emas polos (`.circle-arrow`) menjadi pill emas **`Mulai Konsultasi ↗`** dengan efek kilau (`ctaShimmer`), hover lift, dan ikon panah SVG inline.
6. **Back to Top (`#backTop`)**: Ikon panah ke atas SVG inline dengan gradien emas, bayangan glow, dan efek hover lift.
7. **Floating WhatsApp (`floating-wa`)**: Ikon WhatsApp SVG inline dengan label `Chat WhatsApp`.
8. **Lightbox (`#closeLightbox`)**: Ikon tutup (`X`) SVG inline.

## Panduan Penamaan File Screenshot

Gunakan format nama berurutan agar rapi saat dimasukkan ke dokumen skripsi:

- `01-design-system-tokens/01-design-system.png`
- `02-public-desktop-1440/01-beranda.png`, `02-tentang-kami.png`, dst.
- `03-public-mobile-390/01-beranda-mobile.png`, dst.
- `04-admin-dashboard-cms/01-admin-dashboard.png`, dst.
- `05-prototype-user-flows/01-user-flows.png`

## Hasil Kroscek FigCraft vs Aplikasi Web Saat Ini

### 1. Halaman yang Sudah Sesuai di FigCraft
- **Public Desktop (1440) & Mobile (390):** `/`, `/tentang`, `/layanan`, `/portofolio`, `/proses`, `/testimoni`, `/kontak`, `/404`, serta overlay header/navbar/mobile drawer.
- **Admin Dashboard CMS (1440):** `/admin/login`, `/admin`, `/admin/leads`, `/admin/projects`, `/admin/services`, `/admin/testimonials`, `/admin/settings`, serta overlay modal (Tambah, Edit, Hapus) dan Toast Success.
- **Design System & User Flows:** `Design System v1.0` dan `Information Architecture & User Flow Blueprint`.

### 2. Halaman Web Baru yang Belum Ada di FigCraft
Tambahkan frame berikut pada file `.figcraft` agar dokumentasi BAB 4 100% sinkron dengan aplikasi web:

**Public Website (Desktop 1440 & Mobile 390):**
- `/estimator` — Estimasi Biaya Interior
- `/login` — Login / Daftar Akun
- `/akun` — Dashboard Akun Klien

**Admin Dashboard CMS (1440):**
- `/admin/client-projects` — Manajemen Proyek Klien
- `/admin/estimator` — Pengaturan Harga/Estimator
- `/admin/reports` — Laporan & Ekspor
- `/admin/transactions` — Transaksi & Pembayaran
- `/admin/users` — Manajemen Pengguna (termasuk status login aktif & auto-logout)
