# SalingkaPro: Aplikasi Manajemen Sanggar Salingka Art & Culture

Aplikasi mobile untuk mengelola Sanggar Salingka Art & Culture (sanggar tari Minang oleh mahasiswa Minang di Surabaya): anggota, repertoar tari, booking acara, penugasan pemain, absensi latihan, pembukuan, honor otomatis, kalender, dan broadcast pengingat WhatsApp.

> **Tugas Besar Pemrograman Aplikasi Bergerak**  
> **Nama:** Sayyidina Aldhito | **NIM:** 24051214139 | **Dosen:** [Bonda Sisephaputra, M. Kom.]

## Latar Belakang
Pencatatan reservasi, pembukuan, dan pembagian honor pemain di sanggar masih manual sehingga rawan salah dan memakan waktu. Aplikasi ini mendigitalkan alur tersebut. Pengguna aplikasi adalah admin/pengurus sanggar.

## Fitur Utama
- Manajemen anggota (banyak peran per anggota, status aktif/cuti)
- Katalog tari beserta kebutuhan pemain per peran
- Booking acara, klien baru langsung dari form, peringatan jadwal bersamaan
- Penugasan pemain per tari
- Absensi latihan (hadir/tidak) dan rekap kehadiran
- Pembukuan per acara (DP, pelunasan, pengeluaran, kas per job)
- Honor otomatis berbobot jumlah penampilan
- Kalender latihan dan event, broadcast WhatsApp dengan template yang bisa diedit
- Pesan konfirmasi WhatsApp ke klien dan tautan Google Maps

## Teknologi
| Bagian | Teknologi |
|---|---|
| Frontend | Flutter (Dart), Provider, Dio |
| Backend/API | Laravel (PHP) REST API |
| Database | MySQL |

## Struktur Repo
```text
salingka-art-culture/
├── frontend/   # aplikasi Flutter
├── api/        # REST API Laravel
└── db/         # file SQL dan diagram ERD
```

## Cara Menjalankan

### 1. Database
1. Nyalakan MySQL (misalnya lewat Laragon).
2. Buat database `salingka_db`.
3. Database: impor db/salingka_db.sql atau jalankan php artisan migrate.

### 2. Backend (`api/`)
```bash
cd api
composer install
cp .env.example .env        # atur DB_DATABASE=salingka_db, DB_USERNAME, DB_PASSWORD
php artisan key:generate
php artisan migrate
php artisan serve
```
API berjalan di `http://127.0.0.1:8000/api`.

### 3. Frontend (`frontend/`)
```bash
cd frontend
flutter pub get
flutter run -d chrome
```
Alamat API: emulator Android memakai `http://10.0.2.2:8000/api`, HP asli memakai `--dart-define=API_URL=http://IP-LAPTOP:8000/api` (jalankan server dengan `php artisan serve --host=0.0.0.0`).

## Diagram Database (ERD)
![ERD](db/erd.png)

## Endpoint API (Ringkas)
| Resource | Endpoint |
|---|---|
| Anggota, Peran, Tari, Klien, Booking | `/api/members`, `/roles`, `/dances`, `/clients`, `/bookings` |
| Penugasan pemain | `/api/bookings/{id}/assignments` |
| Pembukuan dan honor | `/api/bookings/{id}/transactions`, `/honor` |
| Absensi | `/api/attendances`, `/attendances/rekap` |
| Kalender dan template | `/api/kalender`, `/api/templates` |
| Beranda | `/api/beranda` |

## Tangkapan Layar
<img width="621" height="878" alt="image" src="https://github.com/user-attachments/assets/3cdf5491-4df2-4885-b939-432ddc9fef58" />
<img width="620" height="885" alt="image" src="https://github.com/user-attachments/assets/e31bc6b4-fe1c-4ba6-ab18-a058b7be25ea" />

## Video Demo
( https://youtu.be/DA_GylD2Fk0 ) 

## Pengembangan Selanjutnya
Absensi QR code, notifikasi push, unggah foto, ekspor PDF, login admin.

## Pengembang
Sayyidina Aldhito, 24051214139, Universitas Negeri Surabaya
