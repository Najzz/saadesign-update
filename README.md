# MAISON MODE — Website Pelanggan + Dashboard Admin

Paket ini memisahkan toko menjadi dua halaman:

- `index.html` — website pelanggan. Pelanggan melihat katalog, membuka detail produk, memilih warna dan ukuran, melihat harga per ukuran, mengatur jumlah, lalu checkout lewat WhatsApp.
- `admin.html` — dashboard admin. Pemilik toko login untuk menambah, mengedit, menyembunyikan/menampilkan, dan menghapus produk. Admin dapat mengunggah foto, mengatur warna, ukuran, harga per ukuran, dan stok per ukuran.
- `config.js` — konfigurasi koneksi Supabase dan nomor WhatsApp toko.
- `setup.sql` — tabel database, kebijakan keamanan, dan bucket foto produk.

## 1. Siapkan Supabase

1. Buat project baru di https://supabase.com/.
2. Buka **SQL Editor** di dashboard Supabase.
3. Buka file `setup.sql`.
4. Ganti semua teks `admin@example.com` di file SQL dengan email admin yang akan dipakai login. Jalankan seluruh SQL.
5. Buka **Authentication → Users → Add user**. Buat satu akun admin menggunakan email dan password yang sama dengan email pada SQL.
6. Di pengaturan Authentication, nonaktifkan pendaftaran publik/sign-up jika opsi tersebut aktif. Admin dibuat dari dashboard Supabase, bukan dari website.
7. Buka **Project Settings → API**. Salin **Project URL** dan **anon/public key**.

## 2. Isi konfigurasi

Buka `config.js`, lalu ubah:

- `SUPABASE_URL`: Project URL dari Supabase.
- `SUPABASE_ANON_KEY`: anon/public key dari Supabase. Jangan gunakan `service_role` key.
- `ADMIN_EMAIL`: email admin yang sama dengan email di `setup.sql`.
- `WHATSAPP_NUMBER`: nomor WhatsApp toko dengan kode negara, tanpa tanda `+`, spasi, atau strip. Contoh format: `6281234567890`.

Simpan file `config.js`.

## 3. Jalankan dan uji

Untuk uji lokal, jalankan folder ini melalui server lokal seperti VS Code Live Server. Hindari membuka `admin.html` langsung dengan `file://` karena autentikasi dan permintaan database perlu origin HTTP/HTTPS.

- Buka `index.html` untuk website pelanggan.
- Buka `admin.html` untuk login admin.
- Login menggunakan akun yang dibuat pada Supabase.
- Tambahkan satu produk percobaan, lalu buka website pelanggan di tab lain dan muat ulang. Produk aktif akan tampil di katalog.

## 4. Publikasikan ke internet

Unggah **seluruh isi folder** ke layanan hosting statis seperti Netlify, Vercel, atau GitHub Pages. Jangan pisahkan `index.html`, `admin.html`, dan `config.js` ke folder/domain berbeda.

Setelah dipublikasikan:

- Alamat utama (`https://alamat-toko.../`) adalah website pelanggan.
- Dashboard admin (`https://alamat-toko.../admin.html`) adalah halaman pemilik toko. Jangan cantumkan link admin di navigasi pelanggan.

Karena database berada di Supabase, perubahan produk yang disimpan admin akan dibaca oleh website pelanggan dari perangkat lain juga.

## Catatan keamanan dan batasan

- Supabase Row Level Security membatasi penambahan, perubahan, dan penghapusan produk hanya untuk email admin yang ditentukan pada `setup.sql`.
- Foto produk disimpan pada bucket `product-images`. Foto dapat dilihat publik, tetapi hanya admin yang ditentukan yang dapat mengunggah atau menghapus.
- `anon/public key` memang digunakan di frontend dan dilindungi oleh RLS. Jangan pernah memasukkan `service_role` key ke `config.js`.
- Stok bersifat opsional. Jika kolom stok dibiarkan kosong, stok dianggap tidak dilacak. Jika stok diisi `0`, ukuran dianggap habis dan tidak bisa dipilih pelanggan.
- Pesanan diarahkan ke WhatsApp. Website ini belum memproses pembayaran online, ongkos kirim otomatis, atau sinkronisasi stok setelah transaksi WhatsApp. Admin perlu memperbarui stok setelah pesanan dikonfirmasi.
- Jika konfigurasi Supabase belum diisi, `index.html` menampilkan produk contoh hanya untuk pratinjau. Dashboard admin tidak bisa login sampai Supabase dikonfigurasi.
