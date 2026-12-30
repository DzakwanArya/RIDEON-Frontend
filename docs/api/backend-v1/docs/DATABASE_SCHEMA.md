# RIDEON — Database Schema
**Revisi dokumen:** 1.0.0-architecture | **Tanggal:** 28 Desember 2026 | **MySQL / Laravel 12 | API v1**

Dokumen ini menyelaraskan rancangan awal 22 Desember 2026 dengan API Contract revisi 1.0.0-architecture dan hasil setup lokal yang dilaporkan pengembang BE. Database lokal: `rideon_db`. Bukan hasil inspeksi langsung struktur database, bukan SQL DDL, dan bukan instruksi untuk menjalankan migration bisnis sekarang.

## 0. Status database

| Status | Arti |
|---|---|
| IMPLEMENTED LOCAL | Fondasi tabel dari migration Laravel/Sanctum yang dilaporkan telah disiapkan; detail fisik masih harus diverifikasi dengan migration dan metadata database lokal. |
| DRAFT | Rancangan tabel, field, index dan relasi modul bisnis; belum diimplementasikan sebagai baseline database. |
| PLANNED | Pekerjaan pendukung mendatang atau lingkungan production belum diverifikasi. |

| Tabel | Fungsi | Status |
|---|---|---|
| users | Akun driver | IMPLEMENTED LOCAL |
| personal_access_tokens | Fondasi token Sanctum | IMPLEMENTED LOCAL |
| incomes | Pendapatan order dan tip | DRAFT |
| expense_categories | Kategori pengeluaran | DRAFT |
| expenses | Pengeluaran driver | DRAFT |
| vehicles | Kendaraan driver | DRAFT |
| service_reminders | Jadwal servis | DRAFT |
| service_records | Riwayat servis | DRAFT |
| notification_settings | Preferensi pengingat | DRAFT |

Cakupan model: 9 tabel, terdiri dari 2 tabel fondasi yang dilaporkan tersedia dan 7 tabel bisnis DRAFT. Tabel infrastruktur Laravel (misalnya migrations, sessions, cache, cache_locks, jobs, job_batches, failed_jobs, password_reset_tokens) tidak dihitung dalam 9 tabel; keberadaan dan pemakaiannya mengikuti migration serta konfigurasi lokal yang perlu diperiksa. Tidak semua tabel infrastruktur wajib digunakan RIDEON.

Koneksi MySQL lokal telah dikonfirmasi melalui pemeriksaan migration dan Health Check API. Baseline arsitektur 32/32 automated tests bukan bukti bahwa schema bisnis telah dimigrasikan. Login/register/logout masih DRAFT meskipun fondasi tabel Sanctum tersedia. Database production masih PLANNED. Jangan menjalankan migrate:fresh, rollback, seed atau migration bisnis pada tahap dokumentasi ini.

## 1. Entity Relationship Diagram (ERD) rancangan

```mermaid
erDiagram
    USERS ||--o{ INCOMES : owns
    USERS ||--o{ EXPENSES : owns
    EXPENSE_CATEGORIES ||--o{ EXPENSES : classifies
    USERS ||--o{ VEHICLES : owns
    USERS ||--o| NOTIFICATION_SETTINGS : configures
    VEHICLES ||--o{ SERVICE_REMINDERS : has
    SERVICE_REMINDERS ||--o{ SERVICE_RECORDS : records
    USERS ||--o{ PERSONAL_ACCESS_TOKENS : authenticates
```

ERD mencakup model target secara keseluruhan, bukan kondisi fisik database saat ini. Tabel USERS dan PERSONAL_ACCESS_TOKENS adalah fondasi IMPLEMENTED LOCAL yang dilaporkan siap; semua tabel lain DRAFT. Hubungan token adalah logis/polymorphic, bukan foreign key SQL langsung ke users. Setiap vehicle dimiliki satu pengguna. Riwayat servis memperoleh vehicle_id secara transitif dari reminder (tidak perlu FK vehicle_id kedua; API tetap mengirim vehicle_id).

### 1.1 Relasi dan kardinalitas

| Parent | Child | Kardinalitas | Kolom penghubung | Status | Kebijakan target |
|---|---|---|---|---|---|
| users | personal_access_tokens | 1 : 0..N (logis) | tokenable_type, tokenable_id | IMPLEMENTED LOCAL (fondasi) | Polymorphic; tanpa FK langsung; pembersihan token saat penghapusan akun masih DRAFT |
| users | incomes | 1 : 0..N | incomes.user_id | DRAFT | RESTRICT |
| users | expenses | 1 : 0..N | expenses.user_id | DRAFT | RESTRICT |
| expense_categories | expenses | 1 : 0..N | expenses.category_id | DRAFT | RESTRICT |
| users | vehicles | 1 : 0..N | vehicles.user_id | DRAFT | RESTRICT |
| vehicles | service_reminders | 1 : 0..N | service_reminders.vehicle_id | DRAFT | RESTRICT |
| service_reminders | service_records | 1 : 0..N | service_records.service_reminder_id | DRAFT | RESTRICT |
| users | notification_settings | 1 : 0..1 | notification_settings.user_id | DRAFT | RESTRICT + UNIQUE(user_id) |

Setiap child bisnis memiliki tepat satu parent untuk masing-masing FK tersebut. Ada 8 relasi konseptual dalam ERD: 7 FK bisnis target dan 1 relasi token polymorphic. Seluruh FK, index dan aturan penghapusan bisnis harus ditinjau kembali pada tahap desain/migration sebelum diimplementasikan.

## 2. Konvensi rancangan (DRAFT untuk tabel bisnis)

- PK id: BIGINT UNSIGNED AUTO_INCREMENT. FK: BIGINT UNSIGNED dengan tipe konsisten.
- Tabel domain memiliki created_at dan updated_at TIMESTAMP nullable sesuai Laravel. Timestamp disimpan dengan konvensi UTC dan dikonversi menjadi ISO 8601 saat diperlukan; tanggal transaksi/servis DATE mengikuti WIB.
- Charset utf8mb4, collation utf8mb4_unicode_ci (sesuaikan server).
- Nilai uang DECIMAL(15,2), bukan FLOAT; dikirim sebagai string decimal. Nilai minimum/maximum juga divalidasi server.
- Tabel users dan personal_access_tokens mengikuti migration Laravel/Sanctum yang sudah ada. Detail kolom fisik aktual wajib mengacu pada migration dan metadata lokal; jangan membuat migration duplikat.
- Tipe, presisi, panjang, default, constraint dan index tabel bisnis pada dokumen ini adalah rancangan. Aturan validasi aplikasi (misalnya rentang tanggal, maksimum panjang, kepemilikan, nilai positif) tidak otomatis menjadi SQL CHECK constraint. Tentukan constraint SQL yang dibutuhkan ketika migration bisnis dibuat.
- Semua field NOT NULL kecuali disebut nullable; default hanya pada field yang tercantum.

## 3. Data dictionary

### users — IMPLEMENTED LOCAL (fondasi)

Data dictionary berikut adalah referensi rancangan akun; cocokkan panjang kolom dan nullability dengan migration aktual.
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| name | VARCHAR(255) bawaan yang lazim; verifikasi migration aktual | required; batas API yang diusulkan 100 karakter |
| email | VARCHAR(255) | UNIQUE |
| email_verified_at | TIMESTAMP | nullable |
| password | VARCHAR(255) | hash, tidak dikirim ke API |
| remember_token | VARCHAR(100) | nullable, tidak dikirim ke API |
| created_at, updated_at | TIMESTAMP | nullable |

Pertahankan migration yang sudah ada jika kompatibel. Validasi API max 100 karakter masih DRAFT, bukan perubahan schema pada tahap ini.

### incomes — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| user_id | BIGINT UNSIGNED | FK users.id |
| platform | VARCHAR(50) | gojek, grab, shopeefood, maxim, other |
| order_amount | DECIMAL(15,2) | > 0 |
| tip_amount | DECIMAL(15,2) | >= 0, default 0.00 |
| income_date | DATE | required |
| description | TEXT | nullable, max 1000 karakter API |
| created_at, updated_at | TIMESTAMP | nullable |

total_amount dihitung dari order_amount + tip_amount; tidak disimpan. Nilai agregat dapat melebihi kapasitas satu baris DECIMAL(15,2); gunakan presisi agregat lebih besar.

### expense_categories — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| name | VARCHAR(100) | required |
| slug | VARCHAR(50) | UNIQUE |
| created_at, updated_at | TIMESTAMP | nullable |

Seeder usulan: fuel (Bensin), food (Makan), parking (Parkir), maintenance (Servis), internet (Internet), other (Lainnya). ID tidak di-hardcode di aplikasi Flutter, ambil GET /expense-categories.

### expenses — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| user_id | BIGINT UNSIGNED | FK users.id |
| category_id | BIGINT UNSIGNED | FK expense_categories.id |
| amount | DECIMAL(15,2) | > 0 |
| expense_date | DATE | required |
| description | TEXT | nullable, max 1000 karakter API |
| created_at, updated_at | TIMESTAMP | nullable |

### vehicles — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| user_id | BIGINT UNSIGNED | FK users.id |
| brand | VARCHAR(100) | required |
| model | VARCHAR(100) | required |
| plate_number | VARCHAR(20) | required, normalized uppercase |
| production_year | SMALLINT UNSIGNED | nullable, >=1900, <= tahun sekarang |
| created_at, updated_at | TIMESTAMP | nullable |

Usulan UNIQUE(user_id, plate_number); satu akun dapat memiliki beberapa kendaraan.

### service_reminders — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| vehicle_id | BIGINT UNSIGNED | FK vehicles.id |
| service_type | VARCHAR(100) | required |
| last_service_date | DATE | required |
| interval_months | SMALLINT UNSIGNED | 1–60 |
| next_service_date | DATE | dihitung backend |
| notes | TEXT | nullable |
| created_at, updated_at | TIMESTAMP | nullable |

Satu kendaraan dapat memiliki beberapa jenis servis, misalnya ganti oli dan servis rutin. days_remaining dan status dihitung saat request. Tidak ada kilometer. Penambahan bulan tanpa overflow; contoh 31 Januari + 1 bulan = akhir Februari.

### service_records — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| service_reminder_id | BIGINT UNSIGNED | FK service_reminders.id |
| service_date | DATE | required |
| notes | TEXT | nullable |
| created_at, updated_at | TIMESTAMP | nullable |

Complete service melakukan INSERT service_records dan UPDATE last_service_date serta next_service_date dalam transaksi atomik. Riwayat diperoleh melalui reminder; vehicle_id di response dihitung dari relasi. Gunakan transaksi/lock untuk menghindari balapan dan pertimbangkan idempotency saat implementasi.

### notification_settings — DRAFT
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| user_id | BIGINT UNSIGNED | FK users.id, UNIQUE |
| service_reminder_enabled | BOOLEAN | default true |
| remind_before_days | TINYINT UNSIGNED | 0–30, default 7 |
| created_at, updated_at | TIMESTAMP | nullable |

Jika belum memiliki row, API mengembalikan default. Tema dan onboarding tetap lokal di Flutter.

### personal_access_tokens — IMPLEMENTED LOCAL (fondasi)

Gunakan migration Sanctum yang sudah tersedia. Tabel berikut merupakan referensi kolom migration; tipe dan index fisik harus diperiksa pada file migration dan metadata database lokal.

| Kolom | Tipe referensi | Constraint / fungsi |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| tokenable_type | VARCHAR | Tipe model pemilik token |
| tokenable_id | BIGINT UNSIGNED | ID model pemilik token |
| name | TEXT atau VARCHAR sesuai migration | Identitas token/device |
| token | VARCHAR(64) | Hash token; UNIQUE |
| abilities | TEXT | nullable |
| last_used_at | TIMESTAMP | nullable |
| expires_at | TIMESTAMP | nullable |
| created_at, updated_at | TIMESTAMP | nullable |

Pasangan tokenable_type dan tokenable_id membentuk relasi polymorphic dengan index sesuai migration. Token asli hanya dikirim saat penerbitan; penyimpanan menggunakan hash, bukan plaintext. Tidak ada FK SQL polymorphic langsung. Pembersihan token saat akun dihapus dan aturan masa berlaku/revocation masih bagian implementasi Authentication API DRAFT. Pastikan hanya ada satu migration create_personal_access_tokens_table yang aktif. Jangan menampilkan token atau hash token pada API, log publik, maupun dokumen.

## 4. Index dan kebijakan relasi (DRAFT untuk tabel bisnis)

| Tabel | Index usulan |
|---|---|
| incomes | (user_id, income_date), (user_id, platform, income_date) |
| expenses | (user_id, expense_date), (user_id, category_id, expense_date) |
| vehicles | UNIQUE(user_id, plate_number) |
| service_reminders | (vehicle_id, next_service_date) |
| service_records | (service_reminder_id, service_date) |
| notification_settings | UNIQUE(user_id) |
| expense_categories | UNIQUE(slug) |

FK ke kategori, vehicle, reminder menggunakan RESTRICT untuk menghindari kehilangan data; penghapusan vehicle yang punya reminder atau reminder yang punya riwayat ditolak oleh API (422). FK user pada data bisnis juga RESTRICT untuk mencegah hapus akun tanpa kebijakan eksplisit; fitur hapus akun tidak ada dalam kontrak v1. Otentikasi dan policy memeriksa kepemilikan setiap request, tidak hanya mengandalkan FK.

## 5. Urutan migration dan seed (rencana; jangan dijalankan pada tahap ini)
1. users (fondasi; verifikasi migration yang sudah tersedia, jangan duplikasi).
2. personal_access_tokens (fondasi; verifikasi hanya satu migration, jangan duplikasi).
3. expense_categories.
4. incomes, expenses, vehicles.
5. service_reminders.
6. service_records.
7. notification_settings.
8. Seed kategori menggunakan slug sebagai kunci idempotent.

Tabel bawaan Laravel untuk cache/jobs/sessions boleh ada sesuai migration bawaan. Tidak wajib dipakai pada konfigurasi development file/sync. Database produksi dibuat terpisah dari lokal.

## 6. Dashboard dan financial report (DRAFT)
Tidak memiliki tabel sendiri pada v1: agregasi per user dan rentang tanggal dari incomes/expenses; total_order_income = SUM(order_amount), total_tip = SUM(tip_amount), total_income = keduanya, total_expense = SUM(amount), net_income = total_income - total_expense. Agregasi kosong bernilai 0.00. Jadwal servis berasal dari service_reminders melalui vehicles user terkait. Untuk formula status dan periode, lihat kontrak API.

## 7. Kesepakatan sebelum implementasi (DRAFT)
Draft percakapan sebelumnya menyebut category string dan tabel service_records sebagai pengingat. Paket ini memilih kategori ternormalisasi dan memisahkan jadwal (service_reminders) dari riwayat (service_records) agar fitur complete dan riwayat tidak kehilangan data. Persetujuan FE/BE masih diperlukan sebelum migration dibuat.


## 8. Pemetaan modul API v1 terhadap database

| Modul API | Tabel atau sumber | Status API |
|---|---|---|
| /test | Tidak memerlukan tabel bisnis | IMPLEMENTED LOCAL |
| /health | Query baca sederhana SELECT 1; tidak memerlukan tabel health | IMPLEMENTED LOCAL |
| /auth/*, /profile | users, personal_access_tokens | DRAFT |
| /settings/notifications | notification_settings | DRAFT |
| /incomes | incomes, termasuk tip_amount | DRAFT |
| /expense-categories | expense_categories | DRAFT |
| /expenses | expenses, expense_categories | DRAFT |
| /vehicles | vehicles | DRAFT |
| /service-reminders | service_reminders, vehicles; service_records untuk complete/history | DRAFT |
| /dashboard | Agregasi incomes, expenses; jadwal service_reminders melalui vehicles | DRAFT |
| /reports | Agregasi incomes, expenses | DRAFT |

GET /up adalah health check bawaan Laravel di luar API v1. Tidak perlu membuat tabel health, tip customer terpisah, dashboard atau financial report pada rancangan v1 ini. Tip disimpan sebagai tip_amount terpisah dari order_amount dalam tabel incomes; dashboard dan laporan dihitung dari sumber transaksi. Tidak ada field kilometer untuk layanan servis; gunakan last_service_date dan interval_months. Jadwal berikutnya dihitung BE, sementara status dan days_remaining dihitung saat request. Relasi kepemilikan dan transaksi complete harus divalidasi/dijaga secara atomik saat implementasi bisnis.

## 9. Verifikasi schema lokal (read-only)

Lakukan pemeriksaan berikut dari root RIDEON-Backend dengan Laragon/MySQL berjalan. Perintah ini ditujukan untuk pemeriksaan migration/metadata saja, tidak membuat tabel atau membaca record akun.

```powershell
# Memeriksa status migration yang sudah ada
php artisan migrate:status

# Memeriksa metadata database lokal
php artisan db:show

# Memeriksa metadata tabel fondasi tanpa membaca record
php artisan db:table users
php artisan db:table personal_access_tokens
```

Cocokkan nama tabel, tipe kolom, nullability, index dan status migration dengan schema aktual. Jangan menyebarkan isi tabel user/token, file .env atau kredensial. Jika dua tabel fondasi belum muncul atau metadata berbeda, catat sebagai temuan untuk diperbaiki pada tahap yang sesuai; jangan menjalankan migration baru untuk sekadar memenuhi dokumen. Tabel bisnis tetap DRAFT sampai migration dan relasinya benar-benar diuji.

## 10. Riwayat revisi

| Revisi | Tanggal | Ringkasan |
|---|---|---|
| 1.0.0-draft | 22 Desember 2026 | Rancangan awal database, ERD dan data dictionary. |
| 1.0.0-architecture | 28 Desember 2026 | Memisahkan 2 tabel fondasi dari 7 rancangan tabel bisnis, memperjelas relasi, melengkapi data dictionary Sanctum, memetakan API v1, serta menambahkan verifikasi schema lokal read-only. |

Revisi ini diajukan untuk acceptance Tahap 3.13.3, bukan persetujuan final migration bisnis. Tidak ada perubahan tipe, field, relasi atau index bisnis dari draft awal. Baseline kontrak API bisnis tetap DRAFT; sinkronisasi OpenAPI dan Postman dilanjutkan pada tahap berikutnya.
