-- ============================================================================
-- TaniSewa MySQL / MariaDB Schema (XAMPP)
-- Sesuai ERD: users, kategori_alat, alat, paket_sewa, transaksi_sewa,
--             detail_transaksi, riwayat_kondisi, pesan_chat
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `tanisewa_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `tanisewa_db`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `pesan_chat`;
DROP TABLE IF EXISTS `riwayat_kondisi`;
DROP TABLE IF EXISTS `detail_transaksi`;
DROP TABLE IF EXISTS `transaksi_sewa`;
DROP TABLE IF EXISTS `paket_sewa`;
DROP TABLE IF EXISTS `alat`;
DROP TABLE IF EXISTS `kategori_alat`;
DROP TABLE IF EXISTS `users`;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Tabel users
CREATE TABLE `users` (
  `id_user` INT NOT NULL AUTO_INCREMENT,
  `nama` VARCHAR(120) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('penyewa', 'admin') NOT NULL DEFAULT 'penyewa',
  `no_hp` VARCHAR(30) DEFAULT NULL,
  `alamat` TEXT DEFAULT NULL,
  `api_token` VARCHAR(128) DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `idx_users_token` (`api_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Tabel kategori_alat
CREATE TABLE `kategori_alat` (
  `id_kategori` INT NOT NULL AUTO_INCREMENT,
  `nama_kategori` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id_kategori`),
  UNIQUE KEY `uq_nama_kategori` (`nama_kategori`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Tabel alat
CREATE TABLE `alat` (
  `id_alat` INT NOT NULL AUTO_INCREMENT,
  `id_kategori` INT NOT NULL,
  `nama_alat` VARCHAR(150) NOT NULL,
  `harga_sewa` DECIMAL(12,2) NOT NULL,
  `stok` INT NOT NULL DEFAULT 0,
  `gambar` VARCHAR(255) DEFAULT NULL,
  `deskripsi` TEXT DEFAULT NULL,
  PRIMARY KEY (`id_alat`),
  KEY `fk_alat_kategori` (`id_kategori`),
  CONSTRAINT `fk_alat_kategori`
    FOREIGN KEY (`id_kategori`) REFERENCES `kategori_alat` (`id_kategori`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Tabel paket_sewa
CREATE TABLE `paket_sewa` (
  `id_paket` INT NOT NULL AUTO_INCREMENT,
  `id_kategori` INT DEFAULT NULL,
  `nama_paket` VARCHAR(150) NOT NULL,
  `durasi_hari` INT NOT NULL DEFAULT 1,
  `harga_paket` DECIMAL(12,2) NOT NULL,
  `gambar` VARCHAR(255) DEFAULT NULL,
  `deskripsi` TEXT DEFAULT NULL,
  PRIMARY KEY (`id_paket`),
  KEY `fk_paket_kategori` (`id_kategori`),
  CONSTRAINT `fk_paket_kategori`
    FOREIGN KEY (`id_kategori`) REFERENCES `kategori_alat` (`id_kategori`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Tabel transaksi_sewa
CREATE TABLE `transaksi_sewa` (
  `id_transaksi` INT NOT NULL AUTO_INCREMENT,
  `id_user` INT NOT NULL,
  `tanggal_sewa` DATE NOT NULL,
  `durasi_hari` INT NOT NULL DEFAULT 1,
  `total_harga` DECIMAL(12,2) NOT NULL,
  `status` ENUM('belum_bayar', 'menunggu_verifikasi', 'dipesan', 'disewa', 'menunggu_denda', 'verifikasi_denda', 'dikembalikan', 'ditolak', 'dibatalkan') NOT NULL DEFAULT 'belum_bayar',
  `metode_bayar` VARCHAR(100) DEFAULT NULL,
  `bukti_bayar` VARCHAR(255) DEFAULT NULL,
  `denda_nominal` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `bukti_denda` VARCHAR(255) DEFAULT NULL,
  `no_hp_penyewa` VARCHAR(30) DEFAULT NULL,
  `alamat_pengiriman` TEXT DEFAULT NULL,
  `waktu_bayar` DATETIME DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_transaksi`),
  KEY `fk_transaksi_user` (`id_user`),
  CONSTRAINT `fk_transaksi_user`
    FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Tabel detail_transaksi
CREATE TABLE `detail_transaksi` (
  `id_detail` INT NOT NULL AUTO_INCREMENT,
  `id_transaksi` INT NOT NULL,
  `id_alat` INT DEFAULT NULL,
  `id_paket` INT DEFAULT NULL,
  `jumlah` INT NOT NULL DEFAULT 1,
  `subtotal` DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (`id_detail`),
  KEY `fk_detail_transaksi` (`id_transaksi`),
  KEY `fk_detail_alat` (`id_alat`),
  KEY `fk_detail_paket` (`id_paket`),
  CONSTRAINT `fk_detail_transaksi`
    FOREIGN KEY (`id_transaksi`) REFERENCES `transaksi_sewa` (`id_transaksi`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_detail_alat`
    FOREIGN KEY (`id_alat`) REFERENCES `alat` (`id_alat`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_detail_paket`
    FOREIGN KEY (`id_paket`) REFERENCES `paket_sewa` (`id_paket`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Tabel riwayat_kondisi
CREATE TABLE `riwayat_kondisi` (
  `id_riwayat` INT NOT NULL AUTO_INCREMENT,
  `id_transaksi` INT NOT NULL,
  `id_alat` INT DEFAULT NULL,
  `status_kondisi` VARCHAR(100) NOT NULL,
  `foto_kondisi` VARCHAR(255) NOT NULL,
  `catatan` TEXT DEFAULT NULL,
  `waktu` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_riwayat`),
  KEY `fk_kondisi_transaksi` (`id_transaksi`),
  KEY `fk_kondisi_alat` (`id_alat`),
  CONSTRAINT `fk_kondisi_transaksi`
    FOREIGN KEY (`id_transaksi`) REFERENCES `transaksi_sewa` (`id_transaksi`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_kondisi_alat`
    FOREIGN KEY (`id_alat`) REFERENCES `alat` (`id_alat`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Tabel pesan_chat
CREATE TABLE `pesan_chat` (
  `id_chat` INT NOT NULL AUTO_INCREMENT,
  `id_pengirim` INT NOT NULL,
  `id_penerima` INT NOT NULL,
  `pesan` TEXT NOT NULL,
  `waktu` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_chat`),
  KEY `fk_chat_pengirim` (`id_pengirim`),
  KEY `fk_chat_penerima` (`id_penerima`),
  CONSTRAINT `fk_chat_pengirim`
    FOREIGN KEY (`id_pengirim`) REFERENCES `users` (`id_user`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_chat_penerima`
    FOREIGN KEY (`id_penerima`) REFERENCES `users` (`id_user`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DATA AWAL OPERASIONAL (Akun Admin & Penyewa + Master Kategori, Alat & Paket)
-- Password Admin (admin@tanisewa.id)     : admin123
-- Password Penyewa (faiz.jati@gmail.com) : penyewa123
-- ============================================================================

INSERT INTO `users` (`id_user`, `nama`, `email`, `password`, `role`, `no_hp`, `alamat`) VALUES
(1, 'Fatur Ceper', 'admin@tanisewa.id', '$2y$10$Hgpy/.aGOZ4/LI85DDajJ.10rHKSAsXk8ZYTIE0935t18L/8ioFyK', 'admin', '0811-2233-4455', 'Gudang TaniSewa Tumpang, Kab. Malang'),
(2, 'Faiz Jati', 'faiz.jati@gmail.com', '$2y$10$AmffmcwdOeqyOtOsm9RGcu0xctP8ON.YNhAuNzWdA7iDMsF4swMiS', 'penyewa', '0812-3456-7890', 'Dusun Krajan RT 02/04, Kec. Tumpang');

INSERT INTO `kategori_alat` (`id_kategori`, `nama_kategori`) VALUES
(1, 'Olah Tanah'),
(2, 'Irigasi'),
(3, 'Panen'),
(4, 'Perawatan');

INSERT INTO `alat` (`id_alat`, `id_kategori`, `nama_alat`, `harga_sewa`, `stok`, `gambar`, `deskripsi`) VALUES
(1, 1, 'Traktor Quick G1000', 250000.00, 4, 'uploads/master/img_01_traktor_tangan_quick_g1000.jpg', 'Mesin diesel 8.5 HP, kondisi prima; Termasuk roda besi, roda karet, dan bajak singkal; Cocok untuk pengolahan lahan sawah basah & kering'),
(2, 2, 'Pompa Air 3 Dim', 95000.00, 6, 'uploads/master/img_04_pompa_air_3_dim.jpg', 'Diameter pipa hisap & buang 3 inci (3 Dim); Debit air hingga 1.000 liter/menit; Termasuk selang spiral hisap 6 meter & saringan'),
(3, 4, 'Sprayer Elektrik 16L', 45000.00, 5, 'uploads/master/img_05_sprayer_elektrik_16l.jpg', 'Kapasitas tangki 16 liter dengan indikator baterai; Termasuk 3 pilihan nozzle semprot kabut & jet; Sekali cas penuh tahan hingga 12 tangki'),
(4, 1, 'Cultivator Mini', 165000.00, 3, 'uploads/master/img_06_cultivator_mini.jpg', 'Mesin bensin 4-tak ringan dan mudah bermanuver; Dilengkapi pisau rotary penggembur & pembuat guludan; Ideal untuk lahan cabai dan sayuran'),
(5, 3, 'Mesin Perontok Padi', 180000.00, 5, 'uploads/master/img_07_mesin_perontok_padi.jpg', 'Kapasitas perontokan hingga 700 kg gabah/jam; Kipas pemisah jerami otomatis hasil gabah bersih; Mudah dipindahkan ke tepi petak sawah'),
(6, 4, 'Mesin Potong Rumput', 55000.00, 7, 'uploads/master/img_08_mesin_potong_rumput.jpg', 'Mesin gendong ergonomis dengan sabuk bahu empuk; Termasuk pisau baja 2 mata dan kepala senar nilon; Irit bahan bakar untuk pembersihan pematang');

INSERT INTO `paket_sewa` (`id_paket`, `id_kategori`, `nama_paket`, `durasi_hari`, `harga_paket`, `gambar`, `deskripsi`) VALUES
(1, 3, 'Paket Panen', 1, 320000.00, 'uploads/master/img_03_paket_panen.jpg', 'Perontok Padi + Sabit + Terpal Panen 6x8m'),
(2, 1, 'Paket Olah Lahan', 1, 310000.00, 'uploads/master/img_01_traktor_tangan_quick_g1000.jpg', 'Traktor Quick G1000 + Pompa Air 3 Dim'),
(3, 3, 'Paket Panen Lengkap', 1, 340000.00, 'uploads/master/img_03_paket_panen.jpg', 'Traktor + Pompa Air + 2 Sprayer Elektrik'),
(4, 2, 'Paket Irigasi Sawah', 1, 175000.00, 'uploads/master/img_04_pompa_air_3_dim.jpg', '2x Pompa Air 3 Dim + Selang Distribusi 50m');
