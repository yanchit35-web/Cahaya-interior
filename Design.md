# Design.md — Sistem Desain Cahaya Interior

> Stack: Astro di Vercel + Supabase. Dokumen ini tidak bergantung pada backend; hanya bagian formulir (§4.6) dan konvensi CMS (§8) yang menyesuaikan.

> Dokumen ini mendeskripsikan desain prototype HTML yang **wajib dipertahankan** pada implementasi Astro.
> Struktur, class, tipografi, ikon, dan perilaku diambil langsung dari 7 file HTML.
>
> ⚠️ **Catatan penting:** `css/style.css` dan `js/main.js` belum diunggah. Nilai bertanda **(≈)** adalah perkiraan dan harus diganti dengan nilai persis dari `style.css` sebelum implementasi. Satu-satunya warna yang terkonfirmasi: `theme-color` **`#151513`**.

---

## 1. Prinsip Desain

| Prinsip | Penerapan |
|---|---|
| **Premium & hangat** | Palet gelap-hangat, aksen emas, foto interior besar |
| **Editorial** | Judul serif (Playfair Display) dengan kata kunci *italic* pada tag `<em>` |
| **Lega** | Whitespace besar, grid longgar, hierarki jelas |
| **Bergerak halus** | Animasi reveal, counter, preloader — tidak mengganggu |
| **Konten-visual** | Gambar adalah pusat cerita; teks singkat dan padat |

## 2. Brand

- **Logo (wordmark):** `CAHAYA` (bold) di atas `INTERIOR` (small, letter-spacing lebar). Markup: `<a class="brand"><b>CAHAYA</b><small>INTERIOR</small></a>`
- **Tagline footer:** *"Creating spaces that inspire, comfort and belong."*
- **Penutup footer:** *"Designed with intention."*
- **Bahasa UI:** Indonesia (`lang="id"`), dengan label eyebrow kapital (mis. `PREMIUM INTERIOR STUDIO`).

## 3. Design Tokens

### 3.1 Warna (≈ — verifikasi dari `style.css`)

| Token | Nilai (≈) | Penggunaan |
|---|---|---|
| `--ink` | `#151513` ✅ | Teks utama, latar gelap, `theme-color` |
| `--bg` | `#F7F4EE` ≈ | Latar halaman (mode terang) |
| `--bg-muted` | `#EFEAE0` ≈ | `.section-muted` |
| `--surface` | `#FFFFFF` ≈ | Kartu, form |
| `--gold` | `#C6A15B` ≈ | `.pill-gold`, eyebrow dash, aksen `<em>` |
| `--text-soft` | `#6B665D` ≈ | Paragraf pendukung |
| `--line` | `rgba(21,21,19,.12)` ≈ | Garis & border |
| `--shade` | `linear-gradient(...rgba(21,21,19,.x))` ≈ | `.hero-shade`, `.inner-hero-shade` |

**Mode gelap** (`#themeToggle`): `--bg` → mendekati `#151513`, teks → krem; token yang sama dipertukarkan lewat atribut `data-theme` pada `<html>` (≈, sesuaikan dengan `main.js`).

### 3.2 Tipografi

| Peran | Font | Bobot |
|---|---|---|
| Heading / display | **Playfair Display** | 400, 500, 600 |
| Body, UI, tombol | **DM Sans** | 400, 500, 600, 700 |

Sumber: Google Fonts (`preconnect` + `display=swap`). Pada Astro, disarankan *self-host* via `@fontsource` agar tidak ada render-blocking.

| Kelas | Peran | Ukuran (≈) |
|---|---|---|
| `.display` | H1 hero | `clamp(3rem, 8vw, 7rem)`, line-height rapat |
| `.heading` | H2 section | `clamp(2rem, 4.5vw, 4rem)` |
| `h3` | Judul kartu | 1.25–1.6 rem |
| `.body-copy` / `.hero-copy` | Paragraf | 1–1.15 rem, line-height 1.7 |
| `.eyebrow` | Label kapital | 0.75 rem, letter-spacing 0.2em, diawali `<span>` garis pendek |
| `small` pada `.brand`, `.footer-label` | Mikro-label | 0.65–0.75 rem, tracking lebar |

Aturan: kata/frasa yang ditekankan pada heading **selalu** dibungkus `<em>` (italic serif, berwarna emas atau lebih lembut).

### 3.3 Spasi, Radius, Bayangan (≈)

- **Container:** max-width ±1280 px, padding horizontal responsif.
- **Section:** padding vertikal ±6–9 rem (desktop), ±4–5 rem (mobile).
- **Radius:** kartu 20–28 px, `pill` 999 px, `circle-arrow` 50%.
- **Bayangan:** lembut, difus (`0 20px 60px rgba(0,0,0,.08)`).

### 3.4 Ikon

**Remix Icon v4.6.0** (`ri-*`). Ikon yang dipakai: `ri-moon-line`, `ri-menu-4-line`, `ri-arrow-up-right-line`, `ri-arrow-right-line`, `ri-arrow-down-line`, `ri-arrow-up-line`, `ri-whatsapp-line`, `ri-mail-line`, `ri-map-pin-line`, `ri-time-line`, `ri-pencil-ruler-2-line`, `ri-award-line`, `ri-team-line`, `ri-customer-service-2-line`, `ri-home-4-line`, `ri-hotel-bed-line`, `ri-tv-2-line`, `ri-layout-grid-line`, `ri-building-2-line`, `ri-hammer-line`, `ri-chat-3-line`, `ri-map-pin-2-line`, `ri-file-list-3-line`, `ri-home-smile-line`, `ri-expand-diagonal-line`, `ri-close-line`.

> Di CMS, ikon disimpan sebagai **string nama class** (mis. `ri-hammer-line`) dari daftar pilihan terbatas (select), bukan input bebas.

## 4. Komponen

### 4.1 Global

| Komponen | Class / ID | Deskripsi & perilaku |
|---|---|---|
| Preloader | `.preloader` > `.preloader-mark` | Layar penuh dengan wordmark; hilang setelah `window.load` |
| Noise overlay | `.noise` | Tekstur grain halus di atas seluruh halaman, `pointer-events:none` |
| Header | `.site-header#header` | Fixed. Di Beranda **transparan**, berubah solid saat scroll (`.scrolled`). Halaman dalam langsung `.scrolled` |
| Navigasi desktop | `.desktop-nav a(.active)` | 7 tautan: Beranda, Tentang Kami, Layanan, Portofolio, Proses, Testimoni, Kontak |
| Alat header | `.header-tools` | `#themeToggle` (`.icon-btn`), tombol `Konsultasi` (`.pill-dark`), `#menuToggle` (mobile) |
| Menu mobile | `.mobile-menu#mobileMenu` | Overlay layar penuh, toggle via `#menuToggle` |
| Footer | `.footer` | 3 kolom: brand + tagline · NAVIGASI · KONTAK; baris bawah © 2026 |
| WhatsApp melayang | `.floating-wa` | Pojok kanan bawah, ikon + teks "Chat WhatsApp", buka tab baru |
| Back to top | `.back-top#backTop` | Muncul setelah scroll tertentu |

### 4.2 Tombol

| Varian | Class | Pemakaian |
|---|---|---|
| Gelap | `.pill.pill-dark` | CTA header "Konsultasi ↗" |
| Emas | `.pill.pill-gold` | CTA utama ("Lihat Portofolio", "Kirim ke WhatsApp") |
| Outline | `.pill.pill-outline` | CTA sekunder di atas gambar ("Konsultasi Gratis") |
| Ikon bulat | `.icon-btn` | Toggle tema |
| Lingkaran panah | `.circle-arrow` | CTA band |
| Teks | `.text-link` | "Semua layanan ↗", "Konsultasikan →" |
| Filter | `.filter(.active)` | Filter portofolio |

Semua tombol: sudut membulat penuh, ikon di kanan, transisi hover (geser ikon/ubah warna).

### 4.3 Hero

**Hero Beranda** `.hero.hero-home`
- `.hero-media` — gambar latar penuh via CSS var `--bg:url(...)` (kandidat parallax/zoom perlahan).
- `.hero-shade` — gradien gelap agar teks terbaca.
- `.hero-content` — eyebrow → H1 `.display.light` ("Ruang indah, *hidup lebih berarti.*") → `.hero-copy` → `.actions` (2 tombol) → `.hero-meta` ("Scroll untuk menjelajah ↓" · "Serang · Banten").
- `.hero-orbit` — teks melingkar dekoratif "DESIGN · DETAIL · QUALITY ·" (berputar perlahan).

**Hero Halaman Dalam** `.inner-hero`
- `.inner-hero-bg` (gambar via `--bg`), `.inner-hero-shade`, eyebrow + H1 `.display.light` dengan `<em>` pada baris kedua. Tentang Kami menambahkan `.hero-copy`.

### 4.4 Section Beranda

| Section | Struktur |
|---|---|
| **Stats strip** `.stats-strip` | 4 kolom `.stats-grid`; angka `strong[data-counter]` beranimasi 0 → target saat terlihat |
| **Keunggulan** | `.split-heading` (kiri heading, kanan paragraf) + `.feature-grid` berisi 4 `.feature-card` (ikon, nomor `small`, h3, p) |
| **Layanan** `.section-muted` | `.section-top` (heading + `.text-link`) + `.service-grid` 6 `.service-card` (nomor, ikon, h3, p; seluruh kartu tautan ke `/layanan#anchor`) |
| **Portofolio** | `.section-top` + `.project-mosaic` 4 `.project-card` (satu `.project-tall`), gambar penuh + overlay kategori & judul |
| **CTA band** `.cta-band` | Latar gelap, heading "Wujudkan ruang *impian Anda.*" + `.circle-arrow` |

### 4.5 Halaman Dalam

| Halaman | Komponen khas |
|---|---|
| **Tentang** | `.two-col` (`.image-frame` + teks `.body-copy`); `.section-dark` + `.vision-grid` (Visi heading, Misi `.clean-list`); `.number-grid` 4 `.number-card` (b = nomor, h3, p) |
| **Layanan** | `.service-detail-grid` berisi `.detail-card#anchor` (`.detail-image` + nomor, h2, p, `.text-link`); layout bergantian kiri/kanan (≈) |
| **Portofolio** | `.filter-row` (Semua, Kitchen, Bedroom, Living Room, Furniture) + `.portfolio-grid#portfolioGrid` berisi `.portfolio-item[data-cat]` (`.tall` untuk varian tinggi), tombol `.open-lightbox[data-src]`; `.lightbox#lightbox` (gambar `#lightboxImg`, tutup `#closeLightbox`) |
| **Proses** | `.process-list` berisi `.process-row` (nomor `span`, `.process-icon`, h2, p) |
| **Testimoni** | `.review-layout`: `.review-intro` (eyebrow, heading, paragraf, `.rating` "★★★★★ 5.0 / 5") + `.reviews` berisi `.review-card` (`.stars`, kutipan, nama `b`, label `small`) |
| **Kontak** | `.contact-grid`: kiri `.contact-list` (WhatsApp, Email, Alamat, Jam operasional dengan ikon & label kapital); kanan `form.contact-form#contactForm`; di bawahnya `.map-section` > `.map-card` + `.map-placeholder` |

### 4.6 Formulir Konsultasi

Field: **Nama** (wajib), **WhatsApp** (wajib), **Email**, **Layanan** (select 6 opsi), **Lokasi**, **Pesan** (wajib, textarea).
Aksi: `Kirim ke WhatsApp` → (versi baru) simpan lewat Supabase Edge Function **lalu** buka `https://wa.me/{nomor}?text={pesan terformat}`.

Perbaikan dari prototype: label "Budget" pada textarea diganti menjadi **"Kebutuhan & Pesan"**; tambahkan select opsional **"Perkiraan Budget"**. Tampilkan pesan error inline & status sukses/gagal; tombol `disabled` + spinner saat mengirim.

## 5. Interaksi & Animasi

| Interaksi | Perilaku | Catatan implementasi Astro |
|---|---|---|
| Preloader | Tampil sampai halaman termuat, lalu fade-out | Script kecil global; batasi durasi maksimum (≤ 1,5 dtk) agar tidak merusak LCP |
| Header scroll | Tambah `.scrolled` setelah scroll > ±40 px (hanya Beranda) | Pada halaman dalam, `.scrolled` statis |
| Reveal on scroll | `.reveal` + `.delay-1…4` → masuk dengan fade/translate saat terlihat | `IntersectionObserver`; hormati `prefers-reduced-motion` |
| Counter | Hitung naik pada `[data-counter]` | Jalankan sekali saat terlihat |
| Dark mode | `#themeToggle`, simpan di `localStorage`, ganti ikon moon/sun | Terapkan tema **inline di `<head>`** untuk mencegah *flash* |
| Menu mobile | `#menuToggle` buka/tutup `.mobile-menu`; kunci scroll body | Tutup saat tautan diklik |
| Filter portofolio | Klik `.filter` → tampil/sembunyikan `.portfolio-item` sesuai `data-cat` | Animasi fade; update `aria-pressed` |
| Lightbox | Klik `.open-lightbox` → tampilkan gambar resolusi besar (`data-src`) | Tambah `Esc`, klik latar, *focus trap*, `aria-modal` |
| Back to top | Tampil setelah scroll, klik → scroll mulus ke atas | |
| Hover kartu | Gambar zoom halus, panah bergeser | CSS only |

## 6. Responsif

| Breakpoint (≈) | Perubahan |
|---|---|
| ≥ 1100 px | Navigasi desktop penuh, grid 3–4 kolom, mosaic proyek |
| 768–1099 px | Grid 2 kolom, nav ringkas |
| < 768 px | `.desktop-nav` disembunyikan → `#menuToggle`; grid 1 kolom; `.floating-wa` menjadi ikon saja; `.two-col`, `.contact-grid`, `.review-layout`, `.vision-grid` menumpuk vertikal |

## 7. Pemetaan Komponen Astro

```
src/
├─ layouts/
│  └─ BaseLayout.astro        # <head>, SEO, preloader, noise, Header, Footer, FloatingWA, BackTop
├─ components/
│  ├─ global/  Header · MobileMenu · Footer · FloatingWhatsApp · BackToTop · ThemeToggle · Preloader
│  ├─ ui/      Pill · TextLink · Eyebrow · SectionHeading · CircleArrow · Reveal
│  ├─ home/    Hero · StatsStrip · FeatureGrid · ServiceGrid · ProjectMosaic · CtaBand
│  ├─ about/   ProfileSection · VisionMission · NumberGrid · TeamGrid
│  ├─ services/ ServiceDetailCard
│  ├─ portfolio/ FilterRow · PortfolioGrid · PortfolioItem · Lightbox
│  ├─ process/ ProcessRow
│  ├─ reviews/ ReviewIntro · ReviewCard
│  └─ contact/ ContactList · ContactForm · MapCard
├─ pages/  index · tentang · layanan · portofolio · proses · testimoni · kontak · 404
│  └─ admin/  (SSR, UI CMS — gaya terpisah, bukan bagian desain publik)
├─ styles/ tokens.css · base.css · components.css   # pindahan dari css/style.css
└─ scripts/ main.ts (theme, header, reveal, counter, filter, lightbox, form)
```

**Strategi migrasi CSS:** salin `style.css` apa adanya ke `src/styles/`, pecah menjadi token → base → komponen **tanpa mengubah nama class** agar hasil visual identik. Refaktor ke CSS scoped hanya setelah visual diff lolos.

## 8. Konvensi Konten untuk CMS

| Elemen | Aturan |
|---|---|
| Judul dengan penekanan | Simpan format `Teks biasa {{kata miring}}` atau field terpisah *judul_baris_1* & *judul_em*; render `<em>` + `<br>` di Astro |
| Eyebrow | Teks pendek, otomatis KAPITAL via CSS |
| Gambar hero | Min. 2200 px lebar, rasio ±16:9, otomatis dibuat varian 640/1024/1600/2200 (WebP) |
| Gambar proyek | Min. 1400 px; cover rasio bebas (mosaic & `.tall` ditentukan flag "tampil tinggi") |
| Deskripsi layanan | ≤ 160 karakter (kartu), ≤ 300 karakter (halaman detail) |
| Testimoni | ≤ 220 karakter; rating 1–5 |
| Ikon | Pilih dari daftar Remix Icon terbatas |

## 9. Aksesibilitas Desain

- Kontras teks di atas gambar dijamin oleh `.hero-shade`; uji ulang saat gambar diganti.
- Semua tombol ikon diberi `aria-label` (tema, menu, tutup lightbox, back-top).
- `<img>` wajib `alt` (field wajib di CMS) dan atribut `width/height` untuk mencegah CLS.
- Fokus terlihat (outline emas) pada elemen interaktif.
- Animasi dinonaktifkan/dikurangi pada `prefers-reduced-motion`.
- Atribut `target="_blank"` disertai `rel="noopener noreferrer"`.

## 10. Checklist Kesesuaian Visual

- [ ] Font, bobot, dan ukuran identik di semua halaman
- [ ] Palet terang & gelap identik
- [ ] Preloader, noise, reveal, counter, orbit berjalan sama
- [ ] Header transparan→solid hanya di Beranda
- [ ] Filter & lightbox berfungsi (+ `Esc`)
- [ ] Form mengikuti alur baru (simpan → WhatsApp)
- [ ] Uji pada 360 / 768 / 1024 / 1440 px
