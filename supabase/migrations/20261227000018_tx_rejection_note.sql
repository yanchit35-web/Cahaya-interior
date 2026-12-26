-- Menambahkan kolom catatan_penolakan pada client_transactions
-- Agar saat admin menolak bukti pembayaran, catatan penolakan tersimpan
-- dan tagihan muncul kembali di akun klien untuk dibayar/upload ulang.

alter table public.client_transactions
  add column if not exists catatan_penolakan text;
