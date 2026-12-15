-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Versi server:                 8.4.3 - MySQL Community Server - GPL
-- OS Server:                    Win64
-- HeidiSQL Versi:               12.8.0.6908
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Membuang struktur basisdata untuk salingka_db
CREATE DATABASE IF NOT EXISTS `salingka_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `salingka_db`;

-- membuang struktur untuk table salingka_db.app_settings
CREATE TABLE IF NOT EXISTS `app_settings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `kunci` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nilai` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_settings_kunci_unique` (`kunci`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.app_settings: ~5 rows (lebih kurang)
INSERT INTO `app_settings` (`id`, `kunci`, `nilai`, `created_at`, `updated_at`) VALUES
	(1, 'latihan_hari', '6', '2026-11-10 23:34:36', '2026-11-10 23:34:36'),
	(2, 'latihan_jam_mulai', '19:00', '2026-11-10 23:34:36', '2026-11-10 23:34:36'),
	(3, 'latihan_waktu', '19.00 WIB - selesai', '2026-11-10 23:34:36', '2026-11-10 23:34:36'),
	(4, 'latihan_tempat', 'Rumah Gadang Gebu Minang', '2026-11-10 23:34:36', '2026-11-10 23:34:36'),
	(5, 'latihan_maps', 'https://maps.app.goo.gl/KmFsnURarUzkJCHH6', '2026-11-10 23:34:36', '2026-11-10 23:34:36'),
	(6, 'pembukuan_kas_persen', '0', '2026-12-09 01:45:09', '2026-12-09 01:45:09');

-- membuang struktur untuk table salingka_db.attendances
CREATE TABLE IF NOT EXISTS `attendances` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `member_id` bigint unsigned NOT NULL,
  `tanggal` date NOT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'hadir',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `attendances_member_id_tanggal_unique` (`member_id`,`tanggal`),
  CONSTRAINT `attendances_member_id_foreign` FOREIGN KEY (`member_id`) REFERENCES `members` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.attendances: ~6 rows (lebih kurang)
INSERT INTO `attendances` (`id`, `member_id`, `tanggal`, `status`, `created_at`, `updated_at`) VALUES
	(1, 8, '2026-11-07', 'hadir', '2026-11-03 23:30:32', '2026-11-03 23:30:32'),
	(3, 8, '2026-11-06', 'hadir', '2026-11-03 23:44:51', '2026-11-03 23:44:51'),
	(5, 8, '2026-11-03', 'hadir', '2026-11-03 23:45:03', '2026-11-03 23:45:03');

-- membuang struktur untuk table salingka_db.bookings
CREATE TABLE IF NOT EXISTS `bookings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `client_id` bigint unsigned NOT NULL,
  `jenis_acara` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tanggal` date NOT NULL,
  `jam_mulai` time DEFAULT NULL,
  `jam_selesai` time DEFAULT NULL,
  `lokasi` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `link_maps` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total_biaya` decimal(12,2) NOT NULL DEFAULT '0.00',
  `kas_tipe` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'nominal',
  `kas_nilai` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'menunggu',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `catatan` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  KEY `bookings_client_id_foreign` (`client_id`),
  CONSTRAINT `bookings_client_id_foreign` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.bookings: ~3 rows (lebih kurang)
INSERT INTO `bookings` (`id`, `client_id`, `jenis_acara`, `tanggal`, `jam_mulai`, `jam_selesai`, `lokasi`, `link_maps`, `total_biaya`, `kas_tipe`, `kas_nilai`, `status`, `created_at`, `updated_at`, `catatan`) VALUES
	(1, 1, 'Pernikahan', '2026-11-20', '19:00:00', '22:00:00', 'Gedung Serbaguna, Surabaya', NULL, 5000000.00, 'nominal', 3000000.00, 'selesai', '2026-11-02 01:54:52', '2026-12-09 03:11:49', NULL),
	(4, 1, 'Pernikahan', '2026-12-05', '22:10:00', '23:55:00', 'rumah gadang', 'https://maps.app.goo.gl/A7qtUKy66FRurWvC9', 5000000.00, 'nominal', 3000000.00, 'selesai', '2026-12-03 07:24:22', '2026-12-09 03:12:04', NULL),
	(6, 1, 'nikahan', '2026-12-11', '19:00:00', '21:00:00', 'rumah gadang', 'https://share.google/W01JFlPr8IBYjFTBe', 3000000.00, 'nominal', 1200000.00, 'lunas', '2026-12-10 00:13:38', '2026-12-15 04:20:47', NULL);

-- membuang struktur untuk table salingka_db.booking_assignments
CREATE TABLE IF NOT EXISTS `booking_assignments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `booking_dance_id` bigint unsigned NOT NULL,
  `member_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `booking_assignments_booking_dance_id_member_id_unique` (`booking_dance_id`,`member_id`),
  KEY `booking_assignments_role_id_foreign` (`role_id`),
  KEY `booking_assignments_member_id_foreign` (`member_id`),
  CONSTRAINT `booking_assignments_booking_dance_id_foreign` FOREIGN KEY (`booking_dance_id`) REFERENCES `booking_dances` (`id`) ON DELETE CASCADE,
  CONSTRAINT `booking_assignments_member_id_foreign` FOREIGN KEY (`member_id`) REFERENCES `members` (`id`) ON DELETE CASCADE,
  CONSTRAINT `booking_assignments_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.booking_assignments: ~5 rows (lebih kurang)
INSERT INTO `booking_assignments` (`id`, `booking_dance_id`, `member_id`, `role_id`, `created_at`, `updated_at`) VALUES
	(5, 1, 8, 1, '2026-12-09 02:40:21', '2026-12-09 02:40:21'),
	(7, 4, 8, 1, '2026-12-09 05:56:10', '2026-12-09 05:56:10'),
	(8, 8, 8, 1, '2026-12-10 00:14:01', '2026-12-10 00:14:01');

-- membuang struktur untuk table salingka_db.booking_dances
CREATE TABLE IF NOT EXISTS `booking_dances` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `booking_id` bigint unsigned NOT NULL,
  `dance_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `booking_dances_booking_id_foreign` (`booking_id`),
  KEY `booking_dances_dance_id_foreign` (`dance_id`),
  CONSTRAINT `booking_dances_booking_id_foreign` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `booking_dances_dance_id_foreign` FOREIGN KEY (`dance_id`) REFERENCES `dances` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.booking_dances: ~3 rows (lebih kurang)
INSERT INTO `booking_dances` (`id`, `booking_id`, `dance_id`, `created_at`, `updated_at`) VALUES
	(1, 1, 1, '2026-11-02 01:54:52', '2026-11-02 01:54:52'),
	(4, 4, 2, '2026-12-03 07:24:22', '2026-12-03 07:24:22'),
	(5, 4, 1, '2026-12-03 07:24:22', '2026-12-03 07:24:22'),
	(8, 6, 2, '2026-12-10 00:13:38', '2026-12-10 00:13:38');

-- membuang struktur untuk table salingka_db.cache
CREATE TABLE IF NOT EXISTS `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.cache: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.cache_locks
CREATE TABLE IF NOT EXISTS `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.cache_locks: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.clients
CREATE TABLE IF NOT EXISTS `clients` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `no_wa` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sumber` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.clients: ~2 rows (lebih kurang)
INSERT INTO `clients` (`id`, `nama`, `no_wa`, `sumber`, `created_at`, `updated_at`) VALUES
	(1, 'Bu Siti', '6281234567890', 'WhatsApp', '2026-11-02 01:26:14', '2026-11-02 01:26:14'),
	(2, 'adzra', '082316033638', 'WhatsApp', '2026-11-02 02:16:49', '2026-11-02 02:16:49');

-- membuang struktur untuk table salingka_db.dances
CREATE TABLE IF NOT EXISTS `dances` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nama_tari` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kategori` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Tradisional',
  `durasi_menit` smallint unsigned DEFAULT NULL,
  `harga_dasar` decimal(12,2) NOT NULL DEFAULT '0.00',
  `deskripsi` text COLLATE utf8mb4_unicode_ci,
  `status_aktif` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.dances: ~3 rows (lebih kurang)
INSERT INTO `dances` (`id`, `nama_tari`, `kategori`, `durasi_menit`, `harga_dasar`, `deskripsi`, `status_aktif`, `created_at`, `updated_at`) VALUES
	(1, 'Tari Pasambahan', 'Tradisional', NULL, 0.00, 'Tari penyambutan tamu', 1, '2026-11-01 12:51:01', '2026-11-01 12:51:01'),
	(2, 'bagurau', 'Tradisional', NULL, 0.00, 'bercanda', 1, '2026-11-01 13:00:34', '2026-11-01 13:00:34'),
	(3, 'Tari Piring Badarai', 'Tradisional', NULL, 0.00, 'Tari piring badarai merupakan tari piring kreasi yang menggunakan instrumen musik', 1, '2026-11-04 01:50:07', '2026-11-04 01:50:07');

-- membuang struktur untuk table salingka_db.dance_roles
CREATE TABLE IF NOT EXISTS `dance_roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `dance_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `jumlah_orang` int unsigned NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `dance_roles_dance_id_foreign` (`dance_id`),
  KEY `dance_roles_role_id_foreign` (`role_id`),
  CONSTRAINT `dance_roles_dance_id_foreign` FOREIGN KEY (`dance_id`) REFERENCES `dances` (`id`) ON DELETE CASCADE,
  CONSTRAINT `dance_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.dance_roles: ~9 rows (lebih kurang)
INSERT INTO `dance_roles` (`id`, `dance_id`, `role_id`, `jumlah_orang`, `created_at`, `updated_at`) VALUES
	(1, 1, 1, 5, NULL, NULL),
	(2, 1, 2, 1, NULL, NULL),
	(3, 2, 1, 10, NULL, NULL),
	(4, 2, 2, 1, NULL, NULL),
	(5, 2, 3, 6, NULL, NULL),
	(6, 3, 1, 5, NULL, NULL),
	(7, 1, 5, 1, NULL, NULL),
	(8, 1, 4, 2, NULL, NULL),
	(9, 1, 3, 4, NULL, NULL),
	(10, 1, 7, 1, NULL, NULL);

-- membuang struktur untuk table salingka_db.failed_jobs
CREATE TABLE IF NOT EXISTS `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.failed_jobs: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.honor_payments
CREATE TABLE IF NOT EXISTS `honor_payments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `booking_id` bigint unsigned NOT NULL,
  `member_id` bigint unsigned NOT NULL,
  `jumlah_penampilan` int unsigned NOT NULL,
  `jumlah_honor` decimal(12,2) NOT NULL,
  `status_bayar` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'belum',
  `tanggal_bayar` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `honor_payments_booking_id_foreign` (`booking_id`),
  KEY `honor_payments_member_id_foreign` (`member_id`),
  CONSTRAINT `honor_payments_booking_id_foreign` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `honor_payments_member_id_foreign` FOREIGN KEY (`member_id`) REFERENCES `members` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=76 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.honor_payments: ~4 rows (lebih kurang)
INSERT INTO `honor_payments` (`id`, `booking_id`, `member_id`, `jumlah_penampilan`, `jumlah_honor`, `status_bayar`, `tanggal_bayar`, `created_at`, `updated_at`) VALUES
	(72, 1, 8, 1, 150000.00, 'belum', NULL, '2026-12-09 02:42:55', '2026-12-09 03:01:20'),
	(74, 6, 8, 1, 900000.00, 'sudah', '2026-12-10', '2026-12-10 00:14:04', '2026-12-10 00:16:41');

-- membuang struktur untuk table salingka_db.honor_rates
CREATE TABLE IF NOT EXISTS `honor_rates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `jumlah_penampilan` int unsigned NOT NULL,
  `nominal` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `honor_rates_jumlah_penampilan_unique` (`jumlah_penampilan`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.honor_rates: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.jobs
CREATE TABLE IF NOT EXISTS `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.jobs: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.job_batches
CREATE TABLE IF NOT EXISTS `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.job_batches: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.members
CREATE TABLE IF NOT EXISTS `members` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gelar_adat` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `no_hp` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `kampus` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tahun_masuk` smallint unsigned DEFAULT NULL,
  `status_aktif` tinyint(1) NOT NULL DEFAULT '1',
  `status_keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `bank` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `no_rekening` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `atas_nama` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.members: ~3 rows (lebih kurang)
INSERT INTO `members` (`id`, `nama`, `gelar_adat`, `no_hp`, `kampus`, `tahun_masuk`, `status_aktif`, `status_keterangan`, `created_at`, `updated_at`, `bank`, `no_rekening`, `atas_nama`) VALUES
	(8, 'adzra', NULL, '6282316033638', 'UPN Veteran Jatim', 2024, 1, NULL, '2026-11-01 05:24:15', '2026-12-15 04:09:33', NULL, NULL, NULL),
	(12, 'abi', NULL, '62895618311425', 'Lainnya', 2026, 0, NULL, '2026-12-03 12:35:15', '2026-12-03 12:38:03', NULL, NULL, NULL),
	(13, 'faiq', NULL, '6281234870926', 'UNESA', 2024, 1, NULL, '2026-12-15 04:08:56', '2026-12-15 04:08:56', NULL, NULL, NULL);

-- membuang struktur untuk table salingka_db.member_roles
CREATE TABLE IF NOT EXISTS `member_roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `member_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `member_roles_member_id_role_id_unique` (`member_id`,`role_id`),
  KEY `member_roles_role_id_foreign` (`role_id`),
  CONSTRAINT `member_roles_member_id_foreign` FOREIGN KEY (`member_id`) REFERENCES `members` (`id`) ON DELETE CASCADE,
  CONSTRAINT `member_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.member_roles: ~6 rows (lebih kurang)
INSERT INTO `member_roles` (`id`, `member_id`, `role_id`, `created_at`, `updated_at`) VALUES
	(6, 8, 1, NULL, NULL),
	(10, 12, 5, NULL, NULL),
	(11, 12, 7, NULL, NULL),
	(12, 12, 1, NULL, NULL),
	(13, 13, 7, NULL, NULL),
	(14, 13, 1, NULL, NULL),
	(15, 13, 4, NULL, NULL),
	(16, 13, 3, NULL, NULL),
	(17, 8, 7, NULL, NULL),
	(18, 8, 2, NULL, NULL);

-- membuang struktur untuk table salingka_db.message_templates
CREATE TABLE IF NOT EXISTS `message_templates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `kode` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isi` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `message_templates_kode_unique` (`kode`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.message_templates: ~1 rows (lebih kurang)
INSERT INTO `message_templates` (`id`, `kode`, `isi`, `created_at`, `updated_at`) VALUES
	(1, 'latihan', '*REMINDER*\n\n*[EVENT SALINGKA ART & CULTURE]*\n\n🌷 *Halo, Dunsanak Salingka Art & Culture* 💃🏻✨\n\nKami beritahukan bahwa akan ada *{acara}* pada :\n\n📅 *Hari:* {hari_tanggal}\n⏰ *Waktu:* {waktu}\n📍 *Tempat:* {tempat} ({maps})\n💃 *Tari:* {tari}\n\nMohon yang bertugas hadir tepat waktu dan mempersiapkan diri ya! 🤗💗\n\nDepartemen Seni dan Olahraga\n===================\n#IMAMISURABAYA\n#SALINGKAART&CULTURE\n#MAHASISWAMINANG', '2026-11-10 23:34:17', '2026-11-11 00:25:54');

-- membuang struktur untuk table salingka_db.migrations
CREATE TABLE IF NOT EXISTS `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.migrations: ~16 rows (lebih kurang)
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
	(1, '0001_01_01_000000_create_users_table', 1),
	(2, '0001_01_01_000001_create_cache_table', 1),
	(3, '0001_01_01_000002_create_jobs_table', 1),
	(4, '2026_10_29_104408_create_members_table', 2),
	(5, '2026_10_29_104423_create_roles_table', 2),
	(6, '2026_10_29_104430_create_dances_table', 2),
	(7, '2026_10_29_104453_create_clients_table', 2),
	(8, '2026_10_29_104501_create_bookings_table', 2),
	(9, '2026_10_29_104509_create_booking_dances_table', 2),
	(10, '2026_10_29_104515_create_booking_assignments_table', 2),
	(11, '2026_10_29_104521_create_attendances_table', 2),
	(12, '2026_10_29_104531_create_transactions_table', 2),
	(13, '2026_10_29_104537_create_honor_rates_table', 2),
	(14, '2026_10_29_104547_create_honor_payments_table', 2),
	(15, '2026_10_29_104553_create_member_roles_table', 2),
	(16, '2026_10_29_104559_create_dance_roles_table', 2),
	(17, '2026_10_29_112521_create_personal_access_tokens_table', 3),
	(18, '2026_11_01_194433_add_status_aktif_to_dances_table', 4),
	(19, '2026_11_02_084714_add_jam_to_bookings_table', 5),
	(20, '2026_11_02_092107_add_link_maps_to_bookings_table', 6),
	(21, '2026_11_04_073530_add_kas_to_bookings_table', 7),
	(22, '2026_11_11_062533_create_message_templates_table', 8),
	(23, '2026_11_24_091124_add_profil_to_members_table', 9),
	(24, '2026_11_24_093443_add_katalog_to_dances_table', 10),
	(25, '2026_12_03_143447_add_rekening_and_kategori', 11),
	(26, '2026_12_04_000001_update_transactions_for_monthly_bookkeeping', 12),
	(27, '2026_12_09_000001_remove_menunggu_and_link_honor_transactions', 13),
	(28, '2026_12_15_000001_cascade_member_foreign_keys', 14);

-- membuang struktur untuk table salingka_db.password_reset_tokens
CREATE TABLE IF NOT EXISTS `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.password_reset_tokens: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.personal_access_tokens
CREATE TABLE IF NOT EXISTS `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.personal_access_tokens: ~0 rows (lebih kurang)

-- membuang struktur untuk table salingka_db.roles
CREATE TABLE IF NOT EXISTS `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nama_peran` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `kategori` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Lainnya',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.roles: ~6 rows (lebih kurang)
INSERT INTO `roles` (`id`, `nama_peran`, `created_at`, `updated_at`, `kategori`) VALUES
	(1, 'Penari', '2026-11-01 11:26:43', '2026-11-01 11:26:43', 'Lainnya'),
	(2, 'Talempong', '2026-11-01 11:27:01', '2026-11-01 11:27:01', 'Lainnya'),
	(3, 'Tambua', '2026-11-01 11:27:20', '2026-11-01 11:27:20', 'Lainnya'),
	(4, 'Silat', '2026-11-01 11:27:31', '2026-11-01 11:27:31', 'Lainnya'),
	(5, 'bansi', '2026-11-02 01:38:07', '2026-11-02 01:38:07', 'Lainnya'),
	(7, 'MC', '2026-11-04 01:51:24', '2026-11-04 01:51:24', 'Lainnya');

-- membuang struktur untuk table salingka_db.sessions
CREATE TABLE IF NOT EXISTS `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.sessions: ~0 rows (lebih kurang)
INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
	('gDYIYBaDn1C9JJ8TMootg9XsDFrXCw0iW2M1t8g3', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJDV3FlcmRaTE1PaDdHVFNwYVZFbTlEdzVOMjBhbFlmWjdBeU5xTDR4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwIiwicm91dGUiOm51bGx9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX19', 1793607311),
	('QMDkRTKjDnh5dzAwk8T9z2urrStM5n16flzlHeDj', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36 Edg/156.0.0.0', 'eyJfdG9rZW4iOiJUZTJxZUl1U3VMT2tWcXJOTndzS3JxeGhuUGlTQkh4R1FPSHJNanNTIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwIiwicm91dGUiOm51bGx9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX19', 1793283047);

-- membuang struktur untuk table salingka_db.transactions
CREATE TABLE IF NOT EXISTS `transactions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `booking_id` bigint unsigned DEFAULT NULL,
  `honor_payment_id` bigint unsigned DEFAULT NULL,
  `sumber` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'event',
  `jenis` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kategori` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Kas Masuk',
  `keterangan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `catatan` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status_label` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `jumlah` decimal(12,2) NOT NULL,
  `tanggal` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `transactions_booking_id_foreign` (`booking_id`),
  KEY `transactions_honor_payment_id_foreign` (`honor_payment_id`),
  CONSTRAINT `transactions_booking_id_foreign` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `transactions_honor_payment_id_foreign` FOREIGN KEY (`honor_payment_id`) REFERENCES `honor_payments` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.transactions: ~8 rows (lebih kurang)
INSERT INTO `transactions` (`id`, `booking_id`, `honor_payment_id`, `sumber`, `jenis`, `kategori`, `keterangan`, `catatan`, `status_label`, `jumlah`, `tanggal`, `created_at`, `updated_at`) VALUES
	(1, 1, NULL, 'event', 'pemasukan', 'Kas Masuk', 'DP', NULL, NULL, 2000000.00, '2026-11-04', '2026-11-04 00:40:17', '2026-11-04 00:40:17'),
	(2, 1, NULL, 'event', 'pengeluaran', 'Kas Masuk', 'Transport', NULL, NULL, 300000.00, '2026-11-04', '2026-11-04 00:40:37', '2026-11-04 00:40:37'),
	(3, 4, NULL, 'event', 'pemasukan', 'Pelunasan', 'Pelunasan Pernikahan', 'Bu Siti • Dari form booking', 'Terverifikasi', 5000000.00, '2026-12-09', '2026-12-09 01:44:10', '2026-12-09 01:44:10'),
	(9, 1, NULL, 'event', 'pemasukan', 'Pelunasan', 'Pelunasan Pernikahan', 'Bu Siti • Dari form booking', 'Terverifikasi', 5000000.00, '2026-12-09', '2026-12-09 03:00:18', '2026-12-09 03:00:18'),
	(10, 6, NULL, 'event', 'pemasukan', 'DP Masuk', 'DP nikahan', 'Bu Siti • Dari form booking', 'DP Masuk', 1000000.00, '2026-12-10', '2026-12-10 00:13:39', '2026-12-10 00:13:39'),
	(11, 6, NULL, 'event', 'pemasukan', 'Pelunasan', 'Pelunasan nikahan', 'Bu Siti • Dari form booking', 'Terverifikasi', 2000000.00, '2026-12-10', '2026-12-10 00:15:32', '2026-12-10 00:15:32'),
	(12, 6, 74, 'event', 'pengeluaran', 'Bagi Hasil', 'Honor adzra', 'nikahan • 1x tampil', 'Disalurkan', 900000.00, '2026-12-10', '2026-12-10 00:16:41', '2026-12-10 00:16:41'),
	(13, 6, NULL, 'event', 'pengeluaran', 'Bagi Hasil', 'Honor edcc', 'nikahan • 1x tampil', 'Disalurkan', 900000.00, '2026-12-10', '2026-12-10 00:16:51', '2026-12-10 00:16:51');

-- membuang struktur untuk table salingka_db.users
CREATE TABLE IF NOT EXISTS `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Membuang data untuk tabel salingka_db.users: ~0 rows (lebih kurang)

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
