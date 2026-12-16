# TaniSewa — Aplikasi Penyewaan Alat Pertanian (Flutter + XAMPP MySQL + PHP REST API)

Aplikasi **TaniSewa** produksi nyata (*full-stack*) yang menghubungkan aplikasi **Flutter** dengan database **MySQL XAMPP (`tanisewa_db`)** dan **PHP REST API (`C:\xampp\htdocs\tanisewa_api`)**, sesuai dengan **ERD (8 Tabel)**, **Use Case Diagram**, **Activity Diagram**, dan **Sistem Desain TaniSewa Modern**.

---

## 1. Struktur Proyek untuk VS Code

Buka folder proyek ini langsung di **VS Code**:
```powershell
code C:\Users\fatta\.gemini\antigravity\scratch\tanisewa
```

- `lib/` — Kode sumber aplikasi Flutter (Autentikasi, Katalog, Keranjang, Ajukan Sewa, Upload Bukti Pembayaran, Riwayat & Kondisi Alat, Chat Konsultasi 2 Arah, serta Panel Admin lengkap).
- `database/tanisewa_db.sql` — Skema SQL lengkap 8 tabel sesuai ERD (`users`, `kategori_alat`, `alat`, `paket_sewa`, `transaksi_sewa`, `detail_transaksi`, `riwayat_kondisi`, `pesan_chat`).
- `backend_xampp/tanisewa_api/` — Kode sumber REST API PHP 8.2 yang tersinkronisasi ke `C:\xampp\htdocs\tanisewa_api`.
- `.vscode/` — Konfigurasi siap pakai untuk VS Code (`launch.json` untuk F5 Debug/Run Flutter & `tasks.json` untuk menjalankan XAMPP, sinkronisasi PHP ke `htdocs`, dan import database).

---

## 2. Database XAMPP & phpMyAdmin (8 Tabel Sesuai ERD)

1. Pastikan **Apache** dan **MySQL** di **XAMPP Control Panel** berstatus **Running** (atau jalankan lewat VS Code: `Terminal -> Run Task -> XAMPP: Start Apache & MySQL`).
2. Buka **phpMyAdmin** di browser: `http://localhost/phpmyadmin`
3. Pilih database **`tanisewa_db`** (buka tab **Designer** di phpMyAdmin untuk melihat relasi Foreign Key ke-8 tabel ERD):
   - `users` (`id_user`, `nama`, `email`, `password` [bcrypt], `role` [`penyewa`/`admin`], `no_hp`, `alamat`)
   - `kategori_alat` (`id_kategori`, `nama_kategori`)
   - `alat` (`id_alat`, `id_kategori` FK, `nama_alat`, `harga_sewa`, `stok`, `gambar`, `deskripsi`)
   - `paket_sewa` (`id_paket`, `id_kategori` FK, `nama_paket`, `durasi_hari`, `harga_paket`, `gambar`, `deskripsi`)
   - `transaksi_sewa` (`id_transaksi`, `id_user` FK, `tanggal_sewa`, `durasi_hari`, `total_harga`, `status`, `metode_bayar`, `bukti_bayar`)
   - `detail_transaksi` (`id_detail`, `id_transaksi` FK, `id_alat` FK, `id_paket` FK, `jumlah`, `subtotal`)
   - `riwayat_kondisi` (`id_riwayat`, `id_transaksi` FK, `id_alat` FK, `status_kondisi`, `foto_kondisi`, `catatan`, `waktu`)
   - `pesan_chat` (`id_chat`, `id_pengirim` FK, `id_penerima` FK, `pesan`, `waktu`)

---

## 3. Akun Awal di Database `users`

Anda dapat mendaftarkan akun penyewa baru langsung dari layar **Register** di aplikasi (otomatis tersimpan ke tabel `users` dengan hash bcrypt), atau masuk dengan akun awal berikut:

| Role | Nama | Email | Password |
| :--- | :--- | :--- | :--- |
| **Admin** | Fatur Ceper | `admin@tanisewa.id` | `admin123` |
| **Penyewa** | Faiz Jati | `faiz.jati@gmail.com` | `penyewa123` |

---

## 4. Menjalankan Aplikasi dari VS Code

1. Buka folder `C:\Users\fatta\.gemini\antigravity\scratch\tanisewa` di **VS Code**.
2. Tekan **`F5`** (atau buka tab **Run and Debug**) lalu pilih target:
   - **TaniSewa (Chrome Web)** / **TaniSewa (Microsoft Edge)** -> otomatis terhubung ke `http://localhost/tanisewa_api`
   - **TaniSewa (Android / Perangkat Aktif)**:
     - Untuk **Android Emulator**, URL otomatis memakai `http://10.0.2.2/tanisewa_api`.
     - Untuk **HP Android Fisik (Wi-Fi)**, ketuk tombol **`Server XAMPP`** di pojok kanan atas layar Login lalu masukkan IP Wi-Fi laptop Anda (contoh: `http://192.168.1.10/tanisewa_api`) dan tekan **Tes Koneksi**.
3. Jika Anda mengubah file PHP di folder `backend_xampp/tanisewa_api/` di dalam VS Code, jalankan task **`XAMPP: Sync PHP API ke htdocs`** (`Ctrl+Shift+P` -> `Tasks: Run Task`) agar langsung terbarui di `C:\xampp\htdocs\tanisewa_api`.
