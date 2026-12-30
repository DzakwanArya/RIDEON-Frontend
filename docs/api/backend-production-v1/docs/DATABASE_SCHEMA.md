# RIDEON — Database Schema
**Revisi dokumen:** 1.0.0-production | **Tanggal:** 29 Desember 2026 | **MySQL / Laravel 12 | API v1**

Dokumen ini menyelaraskan schema dengan API Contract revisi 1.0.0-production dan hasil migration, verifikasi metadata serta MySQL runtime yang dilaporkan BE. Database lokal: `rideon_db`. Referensi struktur berdasarkan migration yang dilaporkan, bukan inspeksi langsung database oleh penyusun dokumen.

## 0. Status database

| Status | Arti |
|---|---|
| IMPLEMENTED LOCAL | Tabel domain telah dimigrasikan dan diuji lokal; migration aktual tetap acuan struktur fisik. |
| OPEN | Keputusan yang belum diimplementasikan atau belum disepakati. |
| PLANNED | Pekerjaan pendukung mendatang atau lingkungan production belum diverifikasi. |

| Tabel | Fungsi | Status |
|---|---|---|
| users | Akun driver | IMPLEMENTED LOCAL |
| personal_access_tokens | Fondasi token Sanctum | IMPLEMENTED LOCAL |
| incomes | Pendapatan order dan tip | IMPLEMENTED LOCAL |
| expense_categories | Kategori pengeluaran | IMPLEMENTED LOCAL |
| expenses | Pengeluaran driver | IMPLEMENTED LOCAL |
| vehicles | Kendaraan driver | IMPLEMENTED LOCAL |
| service_reminders | Jadwal servis | IMPLEMENTED LOCAL |
| service_records | Riwayat servis | IMPLEMENTED LOCAL |
| notification_settings | Preferensi pengingat | IMPLEMENTED LOCAL |

Cakupan model: 9 tabel, terdiri dari 2 tabel fondasi dan 7 tabel bisnis yang telah dimigrasikan. Tabel infrastruktur Laravel (misalnya migrations, sessions, cache, cache_locks, jobs, job_batches, failed_jobs, password_reset_tokens) tidak dihitung dalam 9 tabel; keberadaan dan pemakaiannya mengikuti migration serta konfigurasi lokal yang perlu diperiksa. Tidak semua tabel infrastruktur wajib digunakan RIDEON.

MySQL lokal telah diverifikasi: 9/9 tabel domain, enam kategori default, 16/16 runtime smoke tests dan rollback data pengujian PASS. Full regression 75/75 (534 assertions). Database production Railway telah tersedia dan fungsi bisnis lulus production smoke testing; jangan menggunakan migrate:fresh atau rollback pada database yang berisi data pengguna.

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

ERD mencakup sembilan tabel domain yang dilaporkan telah dimigrasikan lokal. Hubungan token adalah logis/polymorphic, bukan foreign key SQL langsung ke users. Setiap vehicle dimiliki satu pengguna. Riwayat servis memperoleh vehicle_id secara transitif dari reminder (tidak perlu FK vehicle_id kedua; API tetap mengirim vehicle_id).

### 1.1 Relasi dan kardinalitas

| Parent | Child | Kardinalitas | Kolom penghubung | Status | Kebijakan target |
|---|---|---|---|---|---|
| users | personal_access_tokens | 1 : 0..N (logis) | tokenable_type, tokenable_id | IMPLEMENTED LOCAL (fondasi) | Polymorphic; tanpa FK langsung; penghapusan akun belum tersedia pada v1 |
| users | incomes | 1 : 0..N | incomes.user_id | IMPLEMENTED LOCAL | RESTRICT |
| users | expenses | 1 : 0..N | expenses.user_id | IMPLEMENTED LOCAL | RESTRICT |
| expense_categories | expenses | 1 : 0..N | expenses.category_id | IMPLEMENTED LOCAL | RESTRICT |
| users | vehicles | 1 : 0..N | vehicles.user_id | IMPLEMENTED LOCAL | RESTRICT |
| vehicles | service_reminders | 1 : 0..N | service_reminders.vehicle_id | IMPLEMENTED LOCAL | RESTRICT |
| service_reminders | service_records | 1 : 0..N | service_records.service_reminder_id | IMPLEMENTED LOCAL | RESTRICT |
| users | notification_settings | 1 : 0..1 | notification_settings.user_id | IMPLEMENTED LOCAL | RESTRICT + UNIQUE(user_id) |

Setiap child bisnis memiliki tepat satu parent untuk masing-masing FK tersebut. Ada 8 relasi konseptual dalam ERD: 7 FK bisnis dan 1 relasi token polymorphic. Relasi, constraint dan index berikut mengacu pada migration bisnis yang dilaporkan telah diuji.

## 2. Konvensi schema (IMPLEMENTED LOCAL)

- PK id: BIGINT UNSIGNED AUTO_INCREMENT. FK: BIGINT UNSIGNED dengan tipe konsisten.
- Tabel domain memiliki created_at dan updated_at TIMESTAMP nullable sesuai Laravel. Timestamp disimpan dengan konvensi UTC dan dikonversi menjadi ISO 8601 saat diperlukan; tanggal transaksi/servis DATE mengikuti WIB.
- Charset utf8mb4, collation utf8mb4_unicode_ci (sesuaikan server).
- Nilai uang DECIMAL(15,2), bukan FLOAT; dikirim sebagai string decimal. Nilai minimum/maximum juga divalidasi server.
- Tabel users dan personal_access_tokens mengikuti migration Laravel/Sanctum yang sudah ada. Detail kolom fisik aktual wajib mengacu pada migration dan metadata lokal; jangan membuat migration duplikat.
- Tipe, presisi, panjang, default, constraint dan index tabel bisnis pada dokumen ini mengacu pada migration yang dilaporkan. Aturan validasi aplikasi (misalnya rentang tanggal, maksimum panjang, kepemilikan, nilai positif) tidak otomatis menjadi SQL CHECK constraint. Validasi API melengkapi constraint database.
- Semua field NOT NULL kecuali disebut nullable; default hanya pada field yang tercantum.

## 3. Data dictionary

### users — IMPLEMENTED LOCAL (fondasi)

Data dictionary berikut adalah referensi rancangan akun; cocokkan panjang kolom dan nullability dengan migration aktual.
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| name | VARCHAR(255) bawaan yang lazim; verifikasi migration aktual | required; batas API 100 karakter |
| email | VARCHAR(255) | UNIQUE |
| email_verified_at | TIMESTAMP | nullable |
| password | VARCHAR(255) | hash, tidak dikirim ke API |
| remember_token | VARCHAR(100) | nullable, tidak dikirim ke API |
| created_at, updated_at | TIMESTAMP | nullable |

Pertahankan migration yang sudah ada jika kompatibel. Validasi API max 100 karakter tidak mengubah kolom users.name.

### incomes — IMPLEMENTED LOCAL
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

### expense_categories — IMPLEMENTED LOCAL
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| name | VARCHAR(100) | required |
| slug | VARCHAR(50) | UNIQUE |
| created_at, updated_at | TIMESTAMP | nullable |

Seeder idempotent terverifikasi: fuel (Bensin), food (Makan), parking (Parkir), maintenance (Servis), internet (Internet), other (Lainnya). ID tidak di-hardcode di aplikasi Flutter, ambil GET /expense-categories.

### expenses — IMPLEMENTED LOCAL
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| user_id | BIGINT UNSIGNED | FK users.id |
| category_id | BIGINT UNSIGNED | FK expense_categories.id |
| amount | DECIMAL(15,2) | > 0 |
| expense_date | DATE | required |
| description | TEXT | nullable, max 1000 karakter API |
| created_at, updated_at | TIMESTAMP | nullable |

### vehicles — IMPLEMENTED LOCAL
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| user_id | BIGINT UNSIGNED | FK users.id |
| brand | VARCHAR(100) | required |
| model | VARCHAR(100) | required |
| plate_number | VARCHAR(20) | required, normalized uppercase |
| production_year | SMALLINT UNSIGNED | nullable, >=1900, <= tahun sekarang |
| created_at, updated_at | TIMESTAMP | nullable |

UNIQUE(user_id, plate_number); satu akun dapat memiliki beberapa kendaraan.

### service_reminders — IMPLEMENTED LOCAL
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

### service_records — IMPLEMENTED LOCAL
| Kolom | Tipe | Constraint |
|---|---|---|
| id | BIGINT UNSIGNED | PK |
| service_reminder_id | BIGINT UNSIGNED | FK service_reminders.id |
| service_date | DATE | required |
| notes | TEXT | nullable |
| created_at, updated_at | TIMESTAMP | nullable |

Complete service melakukan INSERT service_records dan UPDATE last_service_date serta next_service_date dalam transaksi atomik. Riwayat diperoleh melalui reminder; vehicle_id di response dihitung dari relasi. Backend memakai transaksi dan lock; complete ulang pada tanggal sama ditolak 422, bukan mekanisme idempotency key umum.

### notification_settings — IMPLEMENTED LOCAL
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

Pasangan tokenable_type dan tokenable_id membentuk relasi polymorphic dengan index sesuai migration. Token asli hanya dikirim saat penerbitan; penyimpanan menggunakan hash, bukan plaintext. Tidak ada FK SQL polymorphic langsung. Token berlaku 30 hari, logout mencabut token aktif, perubahan password mencabut semua token. Fitur penghapusan akun tidak tersedia pada v1. Pastikan hanya ada satu migration create_personal_access_tokens_table yang aktif. Selain token asli saat register/login, jangan menampilkan token atau hash token pada API, log publik, maupun dokumen.

## 4. Index dan kebijakan relasi (IMPLEMENTED LOCAL)

| Tabel | Index migration |
|---|---|
| incomes | (user_id, income_date), (user_id, platform, income_date) |
| expenses | (user_id, expense_date), (user_id, category_id, expense_date) |
| vehicles | UNIQUE(user_id, plate_number) |
| service_reminders | (vehicle_id, next_service_date) |
| service_records | (service_reminder_id, service_date) |
| notification_settings | UNIQUE(user_id) |
| expense_categories | UNIQUE(slug) |

FK ke kategori, vehicle, reminder menggunakan RESTRICT untuk menghindari kehilangan data; penghapusan vehicle yang punya reminder atau reminder yang punya riwayat ditolak oleh API (422). FK user pada data bisnis juga RESTRICT untuk mencegah hapus akun tanpa kebijakan eksplisit; fitur hapus akun tidak ada dalam kontrak v1. Otentikasi dan policy memeriksa kepemilikan setiap request, tidak hanya mengandalkan FK.

## 5. Urutan migration dan seed (referensi implementasi)
1. users (fondasi; verifikasi migration yang sudah tersedia, jangan duplikasi).
2. personal_access_tokens (fondasi; verifikasi hanya satu migration, jangan duplikasi).
3. expense_categories.
4. incomes, expenses, vehicles.
5. service_reminders.
6. service_records.
7. notification_settings.
8. Seed kategori menggunakan slug sebagai kunci idempotent.

Tabel bawaan Laravel untuk cache/jobs/sessions boleh ada sesuai migration bawaan. Tidak wajib dipakai pada konfigurasi development file/sync. Database produksi dibuat terpisah dari lokal.

## 6. Dashboard dan financial report (IMPLEMENTED LOCAL)
Tidak memiliki tabel sendiri pada v1: agregasi per user dan rentang tanggal dari incomes/expenses; total_order_income = SUM(order_amount), total_tip = SUM(tip_amount), total_income = keduanya, total_expense = SUM(amount), net_income = total_income - total_expense. Agregasi kosong bernilai 0.00. Jadwal servis berasal dari service_reminders melalui vehicles user terkait. Untuk formula status dan periode, lihat kontrak API.

## 7. Catatan koordinasi FE/BE
Kategori ternormalisasi dan jadwal/riwayat terpisah telah diimplementasikan. Tidak ada kendaraan utama, sinkronisasi offline, atau tabel report pada schema v1; perubahan schema berikutnya memerlukan koordinasi.


## 8. Pemetaan modul API v1 terhadap database

| Modul API | Tabel atau sumber | Status API |
|---|---|---|
| /test | Tidak memerlukan tabel bisnis | IMPLEMENTED LOCAL |
| /health | Query baca sederhana SELECT 1; tidak memerlukan tabel health | IMPLEMENTED LOCAL |
| /auth/*, /profile | users, personal_access_tokens | IMPLEMENTED LOCAL |
| /settings/notifications | notification_settings | IMPLEMENTED LOCAL |
| /incomes | incomes, termasuk tip_amount | IMPLEMENTED LOCAL |
| /expense-categories | expense_categories | IMPLEMENTED LOCAL |
| /expenses | expenses, expense_categories | IMPLEMENTED LOCAL |
| /vehicles | vehicles | IMPLEMENTED LOCAL |
| /service-reminders | service_reminders, vehicles; service_records untuk complete/history | IMPLEMENTED LOCAL |
| /dashboard | Agregasi incomes, expenses; jadwal service_reminders melalui vehicles | IMPLEMENTED LOCAL |
| /reports | Agregasi incomes, expenses | IMPLEMENTED LOCAL |

GET /up adalah health check bawaan Laravel di luar API v1. Tidak perlu membuat tabel health, tip customer terpisah, dashboard atau financial report pada rancangan v1 ini. Tip disimpan sebagai tip_amount terpisah dari order_amount dalam tabel incomes; dashboard dan laporan dihitung dari sumber transaksi. Tidak ada field kilometer untuk layanan servis; gunakan last_service_date dan interval_months. Jadwal berikutnya dihitung BE, sementara status dan days_remaining dihitung saat request. Relasi kepemilikan divalidasi oleh API dan complete dijaga secara atomik.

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

Cocokkan nama tabel, tipe kolom, nullability, index dan status migration dengan schema aktual. Jangan menyebarkan isi tabel user/token, file .env atau kredensial. Jika dua tabel fondasi belum muncul atau metadata berbeda, catat sebagai temuan untuk diperbaiki pada tahap yang sesuai; jangan menjalankan migration baru untuk sekadar memenuhi dokumen. Ketujuh tabel bisnis telah diuji lokal dan fungsi terkait diverifikasi melalui production API.

## 10. Riwayat revisi

| Revisi | Tanggal | Ringkasan |
|---|---|---|
| 1.0.0-draft | 22 Desember 2026 | Rancangan awal database, ERD dan data dictionary. |
| 1.0.0-architecture | 28 Desember 2026 | Memisahkan 2 tabel fondasi dari 7 rancangan tabel bisnis, memperjelas relasi, melengkapi data dictionary Sanctum, memetakan API v1, serta menambahkan verifikasi schema lokal read-only. |

| 1.0.0-local | 29 Desember 2026 | 9/9 tabel domain, 6/6 kategori, 16/16 MySQL runtime, rollback PASS. |

Revisi ini mendokumentasikan baseline lokal serta hasil pengujian fungsional production.

## 11. Production Database Verification

- Railway MySQL service: ONLINE
- Production Health Check: PASS
- Expense categories: 6/6 PASS
- Production API smoke testing: 20/20 PASS
- Persistence transaksi, kendaraan dan service history: PASS
- Token revocation: PASS

Verifikasi production dilakukan melalui HTTPS API.
Inspeksi ulang seluruh metadata fisik database production tidak dilakukan.

Tidak ada perubahan struktur tabel dalam revisi dokumentasi ini.
Field is_primary masih menunggu persetujuan bersama FE dan BE.
