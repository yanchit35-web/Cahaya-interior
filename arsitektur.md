# arsitektur.md — Arsitektur Teknis Website Cahaya Interior

| | |
|---|---|
| **Stack** | Frontend **Astro** di **Vercel** · Backend **Supabase** (Postgres, Auth, Storage, Edge Functions) |
| **Versi dokumen** | 2.0 (Draft) · 24 Oktober 2026 — menggantikan versi Laravel |
| **Dokumen terkait** | `PRD.md`, `Design.md` |

---

## 1. Ringkasan Arsitektur

Pendekatan **serverless**: tidak ada server yang dikelola. Supabase menyediakan database, autentikasi, penyimpanan gambar, dan fungsi serverless. Astro menghasilkan halaman publik **statis** dan menjalankan halaman `/admin` sebagai SSR di Vercel.

```
 Admin ──▶ Vercel: Astro SSR  /admin ──── supabase-js (JWT user + RLS) ───┐
                                                                          ▼
 Pengunjung ◀── Vercel CDN: halaman statis ◀── build ── Supabase Postgres + Storage
      │                      ▲                                │
      │                      │ Deploy Hook                    │ perubahan konten
      │                      └──── Edge Function: trigger-deploy ◀── pg_cron (cek "dirty")
      │
      └─ POST form ──▶ Edge Function: submit-lead ──▶ DB (leads) ──▶ Resend (email admin)
                         (Turnstile, rate limit)
```

| Keputusan | Alasan |
|---|---|
| Halaman publik statis (SSG) | Cepat, murah, tetap tampil walau backend bermasalah |
| `/admin` SSR di proyek Astro yang sama | Satu repo & satu deploy; tidak perlu server CMS terpisah |
| Supabase RLS sebagai lapisan keamanan | Aturan akses ada di database, bukan di kode server |
| Lead lewat Edge Function (bukan insert langsung dari browser) | Bisa verifikasi Turnstile, rate limit, kirim email, dan membentuk tautan WhatsApp |
| Rebuild via Deploy Hook | Konten baru tayang dalam beberapa menit tanpa SSR untuk halaman publik |

> **Trade-off dibanding Laravel+Filament:** Supabase tidak punya panel CMS siap pakai, jadi antarmuka admin (form, tabel, upload) **dibangun sendiri**. Sebagai gantinya tidak ada server, patch PHP, atau hosting backend yang dirawat. Supabase Studio tetap tersedia untuk developer, tetapi **bukan** untuk pemilik.

## 2. Teknologi

| Lapisan | Pilihan | Catatan |
|---|---|---|
| Frontend | Astro 5 + TypeScript | `output: 'static'`; halaman admin memakai `export const prerender = false` |
| Adapter | `@astrojs/vercel` | Mendukung SSR per halaman |
| Styling publik | CSS asli prototype | Nama class tidak diubah |
| UI admin | Preact/React *islands* + CSS sederhana | Hanya dimuat di `/admin`, tidak memengaruhi bundle publik |
| Database | Supabase Postgres | RLS aktif di semua tabel |
| Auth | Supabase Auth (email+password, MFA opsional) | Peran disimpan di `profiles.role` |
| Storage | Supabase Storage | Bucket `media` (publik-baca), `private` bila perlu |
| Fungsi serverless | Supabase Edge Functions (Deno) | `submit-lead`, `track-event`, `trigger-deploy` |
| Penjadwal | `pg_cron` + `pg_net` | Memicu rebuild dengan debounce |
| Email | Resend (via Edge Function) | Notifikasi lead |
| Anti-spam | Honeypot + Cloudflare Turnstile + rate limit tabel | |
| Hosting FE | Vercel | Preview deployment per branch, Deploy Hook |
| Analytics | Vercel Analytics atau Plausible + tabel `events` | Mendukung metrik skripsi |
| Client | `@supabase/supabase-js`, `@supabase/ssr` | Sesi admin via cookie di SSR |

## 3. Struktur Repository (satu repo)

```
cahaya-interior/
├─ astro.config.mjs
├─ src/
│  ├─ layouts/BaseLayout.astro
│  ├─ components/            # publik, lihat Design.md §7
│  ├─ pages/                 # index, tentang, layanan, portofolio, proses, testimoni, kontak, 404
│  │  └─ admin/              # login, dashboard, services, projects, ... (SSR)
│  ├─ admin/                 # komponen islands CMS, form schema
│  ├─ lib/
│  │  ├─ supabase.ts         # klien anon (build) + klien server (admin)
│  │  ├─ queries.ts          # getSettings, getProjects, ...
│  │  └─ types.ts            # tipe hasil `supabase gen types`
│  ├─ styles/                # tokens.css, base.css, components.css
│  ├─ scripts/main.ts
│  └─ middleware.ts          # proteksi /admin
├─ supabase/
│  ├─ config.toml
│  ├─ migrations/            # skema SQL + RLS + trigger
│  ├─ seed.sql               # konten awal dari prototype
│  └─ functions/
│     ├─ submit-lead/
│     ├─ track-event/
│     └─ trigger-deploy/
├─ public/                   # favicon, robots.txt
└─ .env.example
```

## 4. Model Data (Postgres)

### 4.1 ERD

```mermaid
erDiagram
    PROFILES ||--o{ LEADS : "assigned_to"
    PROJECT_CATEGORIES ||--o{ PROJECTS : groups
    SERVICES ||--o{ PROJECTS : "related"
    PROJECTS ||--o{ PROJECT_IMAGES : gallery
    SERVICES ||--o{ LEADS : requested
    LEADS ||--o{ LEAD_NOTES : has
    PROFILES ||--o{ AUDIT_LOG : performs
    PAGES ||--o{ PAGE_SECTIONS : contains
```

### 4.2 Tabel

| Tabel | Kolom kunci | Keterangan |
|---|---|---|
| `profiles` | id (= `auth.users.id`), full_name, role (`super_admin`/`admin`/`editor`) | Dibuat otomatis lewat trigger saat user dibuat |
| `site_settings` | key (PK), value (jsonb) | Brand, WA, email, alamat, jam, embed peta, sosial, SEO default |
| `pages` | key (`home`,`about`), seo_title, seo_description, og_image_path | |
| `page_sections` | id, page_key, key (`hero`,`stats`,`features`,`cta`,`profile`,`vision`,`mission`,`values`), content jsonb, sort, is_active | Konten fleksibel Beranda & Tentang |
| `services` | id, slug, icon, title, summary, description, image_path, sort, is_active | `slug` = anchor (`kitchen`, `bedroom`, `tv`, `partisi`, `kanopi`, `custom`) |
| `project_categories` | id, slug, name, sort | `kitchen`, `bedroom`, `living`, `furniture` |
| `projects` | id, slug, title, category_id, service_id, summary, description, location, year, cover_path, cover_alt, is_featured, is_tall, sort, status (`draft`/`published`), published_at | |
| `project_images` | id, project_id, path, alt, sort | Galeri |
| `process_steps` | id, icon, title, description, sort, is_active | Jumlah langkah bebas |
| `testimonials` | id, name, project_label, content, rating (1–5), sort, is_active | |
| `team_members` | id, name, role, bio, photo_path, sort, is_active | |
| `leads` | id, name, phone, email, service_id, location, budget_range, message, status (`new`/`contacted`/`survey`/`deal`/`lost`), assigned_to, source, utm jsonb, ip_hash, created_at | Tidak bisa dibaca publik |
| `lead_notes` | id, lead_id, author_id, note, created_at | |
| `events` | id, name (`wa_click`,`form_submit`,`lightbox_open`,`filter_use`), page, meta jsonb, session_id, created_at | Metrik skripsi, tanpa data pribadi |
| `rate_limits` | key, window_start, count | Pembatas untuk Edge Function |
| `build_state` | id (=1), dirty bool, dirty_since, last_triggered_at, last_status | Debounce rebuild |
| `audit_log` | id, actor_id, table_name, row_id, action, diff jsonb, created_at | Diisi trigger |

**Indeks:** `projects(status, category_id, sort)`, `leads(status, created_at desc)`, `events(name, created_at)`.
**Seed:** `seed.sql` memuat 6 layanan, 4 kategori, 6 proyek, langkah proses, 4 statistik, 4 keunggulan, visi/misi, dan 3 testimoni contoh dari prototype.

### 4.3 Row Level Security (inti keamanan)

| Tabel | Anon (publik) | Editor | Admin | Super Admin |
|---|---|---|---|---|
| konten (`services`, `projects`, `process_steps`, `testimonials`, `team_members`, `page_sections`, `pages`, `project_categories`) | `SELECT` hanya baris `is_active`/`published` | CRUD, **tidak bisa publish** (status dibatasi `draft`) | CRUD penuh | CRUD penuh |
| `site_settings` | `SELECT` kunci publik (view `public_settings`) | — | CRUD | CRUD |
| `leads`, `lead_notes` | **Tidak ada akses** (insert hanya lewat Edge Function dengan service role) | — | CRUD | CRUD |
| `events` | Tidak ada (insert lewat Edge Function) | — | `SELECT` | `SELECT` |
| `profiles` | — | baca diri sendiri | baca semua | CRUD |
| `audit_log`, `build_state` | — | — | `SELECT` | `SELECT` |

Contoh kebijakan:
```sql
create function public.has_role(roles text[]) returns boolean
language sql stable security definer as $$
  select exists (select 1 from profiles p
                 where p.id = auth.uid() and p.role = any(roles));
$$;

alter table projects enable row level security;

create policy "publik baca proyek terbit" on projects
  for select using (status = 'published');

create policy "admin kelola proyek" on projects
  for all using (public.has_role(array['super_admin','admin']))
  with check (public.has_role(array['super_admin','admin']));

create policy "editor kelola draft" on projects
  for all using (public.has_role(array['editor']) and status = 'draft')
  with check (public.has_role(array['editor']) and status = 'draft');
```

## 5. Akses Data

### 5.1 Pembacaan publik (saat build Astro)
Astro memakai klien **anon key** dan query langsung ke tabel/view yang dilindungi RLS — tidak perlu REST API buatan sendiri.

| Halaman | Query (ringkas) |
|---|---|
| Layout semua halaman | `public_settings` |
| `/` | `page_sections` (home), `projects` featured, `services` |
| `/tentang` | `page_sections` (about), `team_members` |
| `/layanan` | `services` urut `sort` |
| `/portofolio` | `project_categories`, `projects` + `cover_path` |
| `/proses` | `process_steps` |
| `/testimoni` | `testimonials` (rata-rata rating dihitung saat build) |
| `/kontak` | `public_settings`, `services` (opsi select) |

```ts
// src/lib/queries.ts
import { supabase } from './supabase';
export async function getProjects() {
  const { data, error } = await supabase
    .from('projects')
    .select('*, category:project_categories(slug,name)')
    .eq('status', 'published')
    .order('sort');
  if (error) throw error;
  return data;
}
```

### 5.2 Edge Functions

| Fungsi | Method | Fungsi | Keamanan |
|---|---|---|---|
| `submit-lead` | POST | Validasi → cek Turnstile & honeypot → rate limit → simpan `leads` → kirim email via Resend → balas `whatsapp_url` | Tanpa JWT (publik), CORS hanya domain situs, service role di dalam fungsi |
| `track-event` | POST | Simpan event analytics (daftar nama diizinkan) | Rate limit; payload dibatasi |
| `trigger-deploy` | POST | Memanggil Vercel Deploy Hook jika `build_state.dirty` | Hanya dipanggil `pg_cron` dengan secret header |

`submit-lead` — request/response:
```json
// POST /functions/v1/submit-lead
{ "name":"Andi Pratama","phone":"081234567890","email":"andi@email.com",
  "service":"kitchen","location":"Cilegon","budget_range":"20-50jt",
  "message":"Ingin kitchen set 3x2 m …","turnstile_token":"…","website":"" }

// 201
{ "message":"Terima kasih, permintaan Anda sudah kami terima.",
  "whatsapp_url":"https://wa.me/62…?text=Halo%20Cahaya%20Interior…" }
// 422 → { "errors": { "phone": "Nomor tidak valid" } }   429 → terlalu banyak permintaan
```
Validasi: nama 2–100; telepon `^(\+62|62|0)8[0-9]{8,12}$`; email opsional; pesan 10–2000; `website` (honeypot) harus kosong. Batas: 5 kiriman/menit dan 20/hari per IP (hash). IP disimpan **hash**, bukan mentah.

## 6. Frontend (Astro di Vercel)

- **Publik:** `output: 'static'`; JS vanilla dari prototype (tema, header, reveal, counter, filter, lightbox, menu); bundle kecil.
- **Form kontak:** `fetch` ke `submit-lead`; sukses → `window.open(whatsapp_url)`. Jika fungsi gagal (jaringan/5xx) → **fallback** langsung ke `wa.me` dengan pesan terformat agar calon klien tidak hilang.
- **Admin:** rute `/admin/*` SSR; `middleware.ts` memeriksa sesi Supabase (cookie via `@supabase/ssr`) dan peran sebelum merender; selain itu redirect ke `/admin/login`. `X-Robots-Tag: noindex`.
- **SEO:** title/description dari CMS, Open Graph, canonical, `@astrojs/sitemap`, `robots.txt`, JSON-LD `LocalBusiness`.
- **URL lama:** `/tentang.html` → `/tentang` dst. lewat `redirects` di `astro.config.mjs` / `vercel.json` (301).
- **Gambar:** dioptimalkan dengan `astro:assets` (service Vercel/sharp) pada saat build; atribut `width/height`, `loading="lazy"` kecuali hero (`fetchpriority="high"`).
- **Font & ikon:** self-host font; ikon Remix Icon hanya ±26 ikon yang dipakai (subset/SVG).

## 7. CMS Admin

### 7.1 Navigasi
```
Dashboard  (lead baru, proyek terbaru, status build, tombol "Terbitkan Ulang")
Konten:  Beranda · Tentang Kami · Layanan · Portofolio (+Kategori) · Proses · Testimoni · Tim
Prospek: Lead / Konsultasi (status, catatan, ekspor CSV)
Pengaturan: Pengaturan Situs · Media · Pengguna & Peran · Log Aktivitas
```

### 7.2 Hak Akses
| Aksi | Super Admin | Admin | Editor |
|---|:-:|:-:|:-:|
| CRUD konten | ✔ | ✔ | ✔ (draft) |
| Publish / hapus | ✔ | ✔ | ✖ |
| Lihat & ekspor lead | ✔ | ✔ | ✖ |
| Pengaturan situs | ✔ | ✔ | ✖ |
| Kelola pengguna | ✔ | ✖ | ✖ |
| Log aktivitas | ✔ | ✔ | ✖ |

Hak ini ditegakkan oleh **RLS** (bagian 4.3); UI hanya menyembunyikan menu.

### 7.3 Upload Gambar
- Batas 8 MB; JPG/PNG/WebP; `alt` wajib.
- Karena fitur *image transformation* Supabase hanya tersedia di paket berbayar, **resize & konversi WebP dilakukan di browser admin** sebelum unggah (varian 800/1400/2200 px) dan path disimpan di tabel.
- Bucket `media` publik-baca; tulis hanya untuk pengguna ber-peran admin/editor (kebijakan Storage).

### 7.4 Alur Publikasi → Rebuild
```mermaid
sequenceDiagram
    participant A as Admin (/admin)
    participant DB as Postgres
    participant C as pg_cron (tiap 2 menit)
    participant E as Edge: trigger-deploy
    participant V as Vercel Deploy Hook
    A->>DB: Simpan / publish konten
    DB->>DB: Trigger set build_state.dirty = true
    C->>E: Jika dirty & > 60 dtk sejak perubahan terakhir
    E->>V: POST Deploy Hook
    E->>DB: dirty=false, last_triggered_at=now()
    V->>V: astro build (query Supabase) → deploy
    A->>DB: Dashboard menampilkan status build
```
Debounce mencegah banyak build saat beberapa item disimpan beruntun. Tombol manual "Terbitkan Ulang" memanggil `trigger-deploy` langsung. Status build ditarik dari API Vercel (opsional) atau dari `last_triggered_at`.

## 8. Keamanan

| Area | Kontrol |
|---|---|
| Transport | HTTPS (Vercel & Supabase) |
| Kunci | `anon key` boleh publik karena dibatasi RLS; **service role key hanya di Edge Function/secret**, tidak pernah di FE |
| Admin | Password kuat, MFA opsional, nonaktifkan *sign-up* publik (admin dibuat lewat undangan), `noindex` |
| RLS | Aktif di semua tabel; uji kebijakan dengan tiap peran (anon, editor, admin) |
| Input | Validasi di Edge Function & `check` constraint DB; sanitasi rich text (allow-list tag) sebelum render |
| Spam | Turnstile, honeypot, rate limit |
| Upload | Validasi MIME/ukuran, nama file diacak, kebijakan Storage per peran |
| Header | CSP, HSTS, X-Frame-Options, Referrer-Policy lewat `vercel.json` |
| Privasi | Lead hanya terlihat admin; IP di-hash; kebijakan retensi lead (mis. 24 bulan) |
| CORS | Edge Function hanya menerima origin domain produksi/preview |
| Backup | Pantau backup Supabase (harian pada paket Pro); di paket gratis jadwalkan `pg_dump` mingguan + salin bucket media |
| Dependensi | `npm audit`, update berkala |

## 9. Lingkungan & Deployment

| Lingkungan | Frontend | Supabase |
|---|---|---|
| Local | `astro dev` | `supabase start` (Docker) |
| Preview/Staging | Vercel Preview per branch | Project Supabase *staging* terpisah |
| Production | Vercel (`cahayainterior.id`) | Project Supabase produksi |

**Variabel lingkungan**
| Vercel (FE) | Supabase (secrets Edge Function) |
|---|---|
| `PUBLIC_SUPABASE_URL`, `PUBLIC_SUPABASE_ANON_KEY` | `SUPABASE_SERVICE_ROLE_KEY` |
| `PUBLIC_TURNSTILE_SITE_KEY`, `PUBLIC_SITE_URL` | `TURNSTILE_SECRET`, `RESEND_API_KEY`, `ADMIN_NOTIFY_EMAIL` |
| *(admin SSR memakai anon key + sesi user, bukan service role)* | `VERCEL_DEPLOY_HOOK_URL`, `CRON_SECRET`, `ALLOWED_ORIGINS` |

**CI/CD**
1. Push ke `main` → Vercel build & deploy otomatis.
2. Migrasi database: `supabase db push` (via GitHub Action) setelah review; jangan ubah skema manual di dashboard produksi.
3. Edge Functions: `supabase functions deploy` dari Action yang sama.
4. `supabase gen types typescript` dijalankan setiap skema berubah agar `types.ts` sinkron.

## 10. Observabilitas & Analytics

| Kebutuhan | Cara |
|---|---|
| Error fungsi | Log Edge Function di dashboard Supabase (+ opsional Sentry) |
| Uptime | UptimeRobot pada situs publik dan endpoint `submit-lead` (OPTIONS) |
| Trafik | Vercel Analytics / Plausible |
| Metrik skripsi | `leads` + `events` → laporan per tanggal di dashboard admin (formulir terkirim, klik WhatsApp, filter, lightbox) selama uji coba 2–4 minggu |
| Performa | Lighthouse CI per rilis |

## 11. Batasan Paket Gratis (perlu diketahui)

| Layanan | Catatan |
|---|---|
| Supabase Free | Proyek **di-pause** bila tidak ada aktivitas sekitar 1 minggu; tanpa backup harian otomatis; tanpa image transformation. Cocok untuk pengembangan/uji coba, **disarankan Pro untuk produksi** |
| Vercel Hobby | Ditujukan untuk penggunaan non-komersial; situs bisnis sebaiknya memakai **Pro** |
| Resend Free | Kuota kirim harian terbatas (cukup untuk notifikasi lead) |

Karena halaman publik statis, situs tetap tampil walau Supabase di-pause; yang terdampak hanya formulir dan admin.

## 12. Pengujian

| Jenis | Alat | Cakupan |
|---|---|---|
| Kebijakan RLS | pgTAP / skrip SQL per peran | anon tidak bisa baca draft/lead; editor tidak bisa publish |
| Edge Function | `deno test` | Validasi, rate limit, honeypot, respons 201/422/429 |
| Visual | Playwright screenshot vs prototype | 4 breakpoint × tema terang/gelap |
| E2E | Playwright | Filter, lightbox, menu mobile, kirim formulir, login admin, tambah proyek |
| Performa & a11y | Lighthouse, axe | Skor ≥ 90 |
| Usability | SUS 5–8 responden | Evaluasi skripsi |

## 13. Urutan Implementasi

1. **Prototype → Astro:** salin `style.css` & `main.js`, render 7 halaman statis identik; visual diff.
2. **Supabase:** skema, RLS, trigger `profiles`/`audit_log`/`build_state`, bucket Storage, `seed.sql`.
3. **Hubungkan Astro ke Supabase** halaman demi halaman (ganti konten *hard-coded*).
4. **Edge Function `submit-lead`** + Turnstile + Resend + fallback WhatsApp.
5. **Admin:** login & middleware → Pengaturan → Layanan/Proses/Testimoni → Portofolio + upload → Lead.
6. **Rebuild otomatis:** trigger dirty, `pg_cron`, `trigger-deploy`, status di dashboard.
7. **SEO, analytics, performa, a11y**, uji RLS.
8. **UAT & pelatihan admin** → produksi → uji coba & SUS.

## 14. Keputusan Arsitektur (ADR)

| # | Keputusan | Alasan | Konsekuensi |
|---|---|---|---|
| ADR-1 | Supabase menggantikan Laravel | Serverless, tanpa server dirawat, Auth/DB/Storage terpadu | Admin harus dibangun sendiri; logika bisnis di Edge Function/SQL |
| ADR-2 | Frontend di Vercel | Integrasi Astro baik, preview per branch, Deploy Hook | Plan Pro disarankan untuk penggunaan bisnis |
| ADR-3 | Admin di dalam proyek Astro (`/admin`, SSR) | Satu repo, satu deploy | Perlu disiplin memisahkan gaya & bundle admin dari situs publik |
| ADR-4 | Halaman publik SSG + rebuild lewat Deploy Hook | Performa & keamanan terbaik | Jeda ±2–4 menit setelah publish |
| ADR-5 | Lead hanya lewat Edge Function | Anti-spam, email, tautan WhatsApp, tanpa insert publik | Tergantung ketersediaan fungsi → ada fallback `wa.me` |
| ADR-6 | RLS sebagai sumber kebenaran hak akses | Aman walau UI dilewati | Kebijakan wajib diuji otomatis |
| ADR-7 | Resize/WebP di browser admin | Menghindari fitur berbayar transformasi | Kualitas bergantung proses klien; batasi ukuran unggahan |
| ADR-8 | Konten Beranda/Tentang dalam `page_sections` (jsonb) | Fleksibel tanpa migrasi | Skema JSON divalidasi di form admin |
| ADR-9 | Class CSS prototype dipertahankan | Desain identik | Refaktor CSS ditunda |

## 15. Pertanyaan Terbuka

1. Siap memakai **Supabase Pro** dan **Vercel Pro** untuk produksi, atau awalnya paket gratis untuk uji coba skripsi?
2. Domain final, dan apakah email notifikasi memakai domain sendiri (Resend butuh verifikasi DNS)?
3. Jumlah langkah proses final (5 vs 6) dan angka statistik asli?
4. Perlu bahasa Inggris pada fase awal?
5. Halaman detail proyek masuk rilis pertama atau fase 2?
6. Kirim `css/style.css` dan `js/main.js` agar token desain & perilaku JS bisa disalin persis.
