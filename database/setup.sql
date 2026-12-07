-- =====================================================================
-- SIMPUPUK - Database db_pupuk_kecamatan (versi baru)
-- PERINGATAN: script ini MENGHAPUS database lama lalu membuat ulang.
-- Jalankan di HeidiSQL: File > Run SQL file (atau paste lalu F9).
-- =====================================================================
DROP DATABASE IF EXISTS db_pupuk_kecamatan;
CREATE DATABASE db_pupuk_kecamatan CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_pupuk_kecamatan;
SET NAMES utf8mb4;

CREATE TABLE desa (
  id_desa           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_desa         VARCHAR(100) NOT NULL UNIQUE,
  kecamatan         VARCHAR(100) NOT NULL DEFAULT 'Kecamatan X',
  status_geografis  ENUM('dataran_rendah','dataran_tinggi') NOT NULL,
  jumlah_penduduk   INT UNSIGNED NOT NULL DEFAULT 0,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE users (
  id_user       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username      VARCHAR(50)  NOT NULL UNIQUE,
  password      VARCHAR(255) NOT NULL,
  nama_lengkap  VARCHAR(100) NOT NULL,
  role          ENUM('admin','dinas','kepala_desa') NOT NULL,
  id_desa       INT UNSIGNED NULL,
  aktif         TINYINT(1) NOT NULL DEFAULT 1,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_desa FOREIGN KEY (id_desa) REFERENCES desa(id_desa) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE komoditas (
  id_komoditas   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_komoditas VARCHAR(100) NOT NULL UNIQUE,
  zona_tanam     ENUM('dataran_rendah','dataran_tinggi','semua') NOT NULL DEFAULT 'semua',
  created_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE pupuk (
  id_pupuk    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_pupuk  VARCHAR(100) NOT NULL UNIQUE,
  satuan      VARCHAR(20)  NOT NULL DEFAULT 'kg',
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE parameter_pupuk (
  id_parameter      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_komoditas      INT UNSIGNED NOT NULL,
  id_pupuk          INT UNSIGNED NOT NULL,
  jumlah_per_hektar DECIMAL(10,2) NOT NULL,
  UNIQUE KEY uq_param (id_komoditas, id_pupuk),
  CONSTRAINT fk_param_kom FOREIGN KEY (id_komoditas) REFERENCES komoditas(id_komoditas) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_param_pup FOREIGN KEY (id_pupuk) REFERENCES pupuk(id_pupuk) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE musim_tanam (
  id_musim         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_musim       VARCHAR(100) NOT NULL UNIQUE,
  tanggal_mulai    DATE NOT NULL,
  tanggal_selesai  DATE NOT NULL,
  status           ENUM('aktif','selesai') NOT NULL DEFAULT 'selesai'
) ENGINE=InnoDB;

-- Luas lahan sekarang PER MUSIM
CREATE TABLE luas_lahan (
  id_luas      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_musim     INT UNSIGNED NOT NULL,
  id_desa      INT UNSIGNED NOT NULL,
  id_komoditas INT UNSIGNED NOT NULL,
  luas_hektar  DECIMAL(10,2) NOT NULL,
  UNIQUE KEY uq_luas (id_musim, id_desa, id_komoditas),
  CONSTRAINT fk_luas_musim FOREIGN KEY (id_musim) REFERENCES musim_tanam(id_musim) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_luas_desa  FOREIGN KEY (id_desa) REFERENCES desa(id_desa) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_luas_kom   FOREIGN KEY (id_komoditas) REFERENCES komoditas(id_komoditas) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE alokasi (
  id_alokasi      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_musim        INT UNSIGNED NOT NULL,
  id_desa         INT UNSIGNED NOT NULL,
  id_pupuk        INT UNSIGNED NOT NULL,
  jumlah_alokasi  DECIMAL(12,2) NOT NULL,
  status          ENUM('draft','ditetapkan') NOT NULL DEFAULT 'draft',
  ditetapkan_oleh INT UNSIGNED NULL,
  ditetapkan_at   DATETIME NULL,
  created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_alokasi (id_musim, id_desa, id_pupuk),
  CONSTRAINT fk_alo_musim FOREIGN KEY (id_musim) REFERENCES musim_tanam(id_musim) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_alo_desa  FOREIGN KEY (id_desa) REFERENCES desa(id_desa) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_alo_pupuk FOREIGN KEY (id_pupuk) REFERENCES pupuk(id_pupuk) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_alo_user  FOREIGN KEY (ditetapkan_oleh) REFERENCES users(id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Realisasi = pencatatan pengiriman (admin) + konfirmasi penerimaan (kepala desa)
CREATE TABLE realisasi (
  id_realisasi       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_alokasi         INT UNSIGNED NOT NULL,
  tanggal_kirim      DATE NOT NULL,
  jumlah_dikirim     DECIMAL(12,2) NOT NULL,
  petugas            VARCHAR(100) NOT NULL,
  plat_kendaraan     VARCHAR(20) NULL,
  kode_verifikasi    CHAR(6) NOT NULL,
  batas_konfirmasi   DATE NOT NULL,
  status             ENUM('dikirim','sesuai','tidak_sesuai','dibatalkan') NOT NULL DEFAULT 'dikirim',
  dibuat_oleh        INT UNSIGNED NULL,
  jumlah_diterima    DECIMAL(12,2) NULL,
  tanggal_terima     DATE NULL,
  foto_bukti         VARCHAR(255) NULL,
  catatan_kades      TEXT NULL,
  dikonfirmasi_oleh  INT UNSIGNED NULL,
  dikonfirmasi_at    DATETIME NULL,
  status_tinjauan    ENUM('tidak_perlu','dalam_pemeriksaan','selesai') NOT NULL DEFAULT 'tidak_perlu',
  tanggapan          TEXT NULL,
  ditinjau_oleh      INT UNSIGNED NULL,
  ditinjau_at        DATETIME NULL,
  created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_real_alokasi FOREIGN KEY (id_alokasi) REFERENCES alokasi(id_alokasi) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_real_dibuat  FOREIGN KEY (dibuat_oleh) REFERENCES users(id_user) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_real_konf    FOREIGN KEY (dikonfirmasi_oleh) REFERENCES users(id_user) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_real_tinjau  FOREIGN KEY (ditinjau_oleh) REFERENCES users(id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE log_aktivitas (
  id_log      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_user     INT UNSIGNED NULL,
  username    VARCHAR(50) NULL,
  aksi        VARCHAR(50) NOT NULL,
  entitas     VARCHAR(50) NOT NULL,
  id_entitas  INT UNSIGNED NULL,
  keterangan  VARCHAR(500) NULL,
  ip_address  VARCHAR(45) NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_log_time (created_at)
) ENGINE=InnoDB;

-- ===================== DATA AWAL =====================
INSERT INTO desa (id_desa,nama_desa,kecamatan,status_geografis,jumlah_penduduk) VALUES
(1,'Sukamaju','Kecamatan X','dataran_rendah',3500),
(2,'Sukamakmur','Kecamatan X','dataran_rendah',2800),
(3,'Sukajaya','Kecamatan X','dataran_tinggi',1500),
(4,'Sukabumi','Kecamatan X','dataran_tinggi',1200),
(5,'Sukadamai','Kecamatan X','dataran_rendah',4000),
(6,'Kertosari','Kecamatan X','dataran_rendah',6000);

INSERT INTO komoditas (id_komoditas,nama_komoditas,zona_tanam) VALUES
(1,'Padi','dataran_rendah'),
(2,'Jagung','dataran_rendah'),
(3,'Sayur Bayam','dataran_tinggi'),
(4,'Kentang','dataran_tinggi'),
(5,'Cabai','dataran_tinggi');

INSERT INTO pupuk (id_pupuk,nama_pupuk,satuan) VALUES
(1,'Urea','kg'),(2,'ZA','kg'),(3,'NPK','kg'),(4,'Organik','kg');

INSERT INTO parameter_pupuk (id_komoditas,id_pupuk,jumlah_per_hektar) VALUES
(1,1,200),(1,2,100),
(2,1,150),(2,2,75),
(3,3,150),(3,4,300),
(4,3,200),(4,4,250),
(5,3,180),(5,4,200);

INSERT INTO musim_tanam (id_musim,nama_musim,tanggal_mulai,tanggal_selesai,status) VALUES
(1,'Musim Hujan 2026/2027','2026-10-01','2027-01-31','aktif');

INSERT INTO luas_lahan (id_musim,id_desa,id_komoditas,luas_hektar) VALUES
(1,1,1,50),(1,1,2,20),
(1,2,1,40),
(1,3,3,15),(1,3,5,10),
(1,4,4,12),
(1,5,1,60),(1,5,2,25),
(1,6,5,10),(1,6,2,15);

-- Password awal: admin123 / dinas123 / kades123  (SEGERA GANTI setelah login)
INSERT INTO users (username,password,nama_lengkap,role,id_desa) VALUES
('admin_kec','$2y$10$EuZxivAq6/TUahAEZWC1IOdL9UTDkzKGnYlmqLnlnhIUA.C/ypzAa','Admin Kecamatan','admin',NULL),
('dinas_pertanian','$2y$10$g.ew6yWBIdvbKUUyZYLXy.sQmGMT0GzVzYxJFw1j5X4M.InxH5g7S','Dinas Pertanian','dinas',NULL),
('kades_sukamaju','$2y$10$oYChEMibYRBYfS9R5.aGBe1ED0uEyTt6IINRLJGhvrc5TBZKR7Uh6','Kepala Desa Sukamaju','kepala_desa',1);
