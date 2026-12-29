# Blueprint Pembaruan FigCraft — Cahaya Interior (BAB 4 Skripsi)

Dokumen ini adalah spesifikasi terstruktur, valid, dan akurat berdasarkan hasil verifikasi langsung aplikasi web **`https://cahaya-interior-serang.vercel.app`** untuk melengkapi file **`cahaya interior dsain figchart.figcraft`**.

> File backup asli: `cahaya interior dsain figchart.figcraft.bak`

---

## 1. Design Tokens & Komponen Tombol Terbaru (`01-design-system-tokens`)

| Token / Komponen | Spesifikasi |
| :--- | :--- |
| **Gold Gradient (CTA)** | `linear-gradient(135deg, #d1a66c 0%, #b58b55 100%)` |
| **Dark Surface** | `#151513` |
| **Header Auth Pill** | Glass/gold outline pill — label **`Login / Daftar`** (atau **`Dashboard Admin`** saat login sebagai admin) |
| **Header CTA Pill** | Gold gradient pill — label **`Konsultasi ↗`**, shimmer (`ctaShimmer`), hover lift `-2px`, ikon SVG inline |
| **Header Theme Toggle** | Circular outline button `40x40` — ikon **Matahari / Bulan SVG inline** otomatis berganti, hover emas |
| **Header Menu Mobile** | Circular outline button `40x40` — ikon **Hamburger SVG inline** |
| **CTA Band Button** | Gold gradient pill — label **`Mulai Konsultasi ↗`** (menggantikan `.circle-arrow` polos), shimmer, hover lift `-3px`, panah geser diagonal |
| **Back to Top Button** | Circular gold gradient `44–48px` — ikon **Panah Atas (`↑`) SVG inline**, glow emas, hover lift `-4px` |
| **Floating WhatsApp** | Green pill — ikon **WhatsApp SVG inline** + label **`Chat WhatsApp`** |
| **Lightbox Close Button** | Circular/clean button — ikon **`×` SVG inline** |

---

## 2. Frame Baru — Public Website (Desktop 1440 & Mobile 390)

### A. `/estimator` — Estimasi Biaya Interior
- **Header:** Brand `CAHAYA INTERIOR`, nav 8 menu, Theme Toggle, `Login / Daftar`, `Konsultasi ↗`.
- **Hero:** Judul *"Simulasi biaya secara mandiri."*
- **Konten Utama:** Form & kartu simulasi estimator biaya interior dengan ikon penggaris SVG.
- **Footer / Floating:** CTA Band (`Mulai Konsultasi ↗`), `Back to Top ↑`, `Chat WhatsApp`.

### B. `/login` — Login / Daftar Akun
- **Card Utama:** Heading **"Masuk ke Akun Anda"**.
- **Tab:** `Masuk` / `Daftar` (dengan ikon).
- **Input:** Email (ikon mail), Kata Sandi (ikon lock + ikon eye toggle).
- **Tombol Utama:** **`Masuk →`**.
- **Floating:** `Chat WhatsApp`.

### C. `/akun` — Dashboard Akun Klien
- **Top Bar:** Ikon menu hamburger, badge **`KLIEN`**, tombol **`Keluar`**.
- **4 Stat Cards:** `PROYEK BERJALAN`, `KEPUTUSAN HARGA AKHIR`, `SUDAH DIBAYAR`, `SISA PEMBAYARAN`.
- **Aksi Cepat Klien:** `Pantau Progres & Desain`, `Riwayat Transaksi & Sisa`, `Ajukan Konsultasi Baru`.
- **Ringkasan Proyek & Konsultasi Terbaru:** Tombol **`Detail Progres`** & **`Ajukan Konsultasi Pertama`**.

---

## 3. Frame Baru — Admin Dashboard CMS (Desktop 1440)

### Data Terverifikasi pada `/admin` (Overview)
- Sidebar: 11 menu navigasi + tautan **`Lihat Website Publik`**.
- Top Bar: Badge **`ADMIN`** + tombol **`Keluar`**.
- 8 KPI Cards terverifikasi:
  - `PROYEK KLIEN BERJALAN`: `0`
  - `KEPUTUSAN HARGA AKHIR`: `Rp 0`
  - `SUDAH DIBAYAR KLIEN`: `Rp 0`
  - `SISA PEMBAYARAN KLIEN`: `Rp 0`
  - `CALON KLIEN (LEADS)`: `0`
  - `PROYEK PORTOFOLIO`: `6`
  - `LAYANAN AKTIF`: `6`
  - `TESTIMONI KLIEN`: `3`
- Quick Actions: **`Semua Calon Klien`**, **`+ Kelola Portofolio`**, **`Ubah Nomor WhatsApp & Info`**.
- Table Actions: **`Kelola Proyek →`**, **`Lihat Semua Leads →`**.

### 5 Halaman Admin Baru yang Perlu Ditambahkan ke FigCraft
1. **`/admin/client-projects`** — Manajemen Proyek Klien (daftar proyek, progres, harga akhir).
2. **`/admin/estimator`** — Pengaturan Harga & Parameter Estimator Biaya.
3. **`/admin/reports`** — Laporan & Ekspor (PDF/ringkasan keuangan & proyek).
4. **`/admin/transactions`** — Transaksi & Pembayaran (nominal dibayar & sisa pembayaran).
5. **`/admin/users`** — Manajemen Pengguna (status login aktif, reset password, hapus akun dengan auto-logout).
