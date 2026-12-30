# RIDEON — API Contract v1
**Revisi dokumen:** 1.0.0-architecture | **Tanggal:** 28 Desember 2026 | **API:** v1 | **Status:** Baseline arsitektur lokal; kontrak bisnis masih DRAFT

## 1. Status dan cara penggunaan
Stack: Laravel 12, MySQL, Laravel Sanctum, Flutter/Dio. Dokumen ini menyelaraskan rancangan 22 Desember 2026 dengan hasil pengujian lokal yang dikonfirmasi pengembang backend sampai Tahap 3.12.6. Dokumen ini tidak menyatakan bahwa seluruh fitur bisnis atau deployment telah selesai.

| Label | Arti |
|---|---|
| IMPLEMENTED LOCAL | Endpoint tersedia dan telah dilaporkan berhasil diuji pada lingkungan lokal. |
| DRAFT | Usulan kontrak untuk pengembangan/mocking FE; belum tersedia sebagai endpoint bisnis. |
| PLANNED | Pekerjaan mendatang, belum diverifikasi. |

Fondasi arsitektur yang sudah dikonfirmasi: API versioning, Sanctum foundation, API Response Helper, global exception handling, HTTP status code, request validation, CORS, dan System Health Check. Sanctum sudah dikonfigurasi sebagai fondasi; register/login/logout dan endpoint private belum diimplementasikan.

- Postman lokal: `http://127.0.0.1:8000/api/v1`.
- Android Emulator: `http://10.0.2.2:8000/api/v1` (server lokal berjalan dan dapat diakses emulator).
- Production (PLANNED): domain HTTPS ditetapkan setelah deployment; Railway/MySQL adalah rencana awal, bukan layanan yang sudah terverifikasi. Jangan menggunakan URL contoh sebagai domain sungguhan.
- Header `Accept: application/json`; request dengan body JSON: `Content-Type: application/json`.
- Untuk endpoint bisnis private DRAFT: `Authorization: Bearer <token>`. Token Sanctum personal access token, bukan JWT; simpan dengan Flutter Secure Storage, jangan log atau commit.
- `GET /api/v1/test` dan `GET /api/v1/health` bersifat public. `GET /up` adalah health check Laravel di luar prefix v1 dan bukan bagian dari envelope kontrak v1.
- OpenAPI, Postman Collection, environment dan Database Schema dari paket awal masih harus disinkronkan pada Tahap 3.13 berikutnya. Untuk sementara gunakan dokumen ini sebagai referensi revisi; jangan menganggap artefak lainnya sudah diperbarui.
- Gunakan contoh DRAFT sebagai mock FE, bukan bukti endpoint tersedia. Semua token/password contoh adalah placeholder; jangan memasukkan secret asli ke dokumen, Postman export atau repository.

### 1.1 Baseline pengujian arsitektur

Hasil berikut berdasarkan konfirmasi pengembang BE, bukan eksekusi ulang server dalam penyusunan dokumen ini.

| Test suite | Hasil |
|---|---:|
| ApiResponseTest | 6/6 |
| GlobalExceptionTest | 7/7 |
| RequestValidationTest | 7/7 |
| CorsTest | 6/6 |
| SystemHealthCheckTest | 6/6 |
| **Combined Architecture Regression** | **32/32 PASS** |

Health Check: Postman 9/9 PASS; automated test 6/6 PASS, termasuk simulasi database failure 503; real database verification 200; final acceptance 20/20 PASS. CORS telah diuji melalui cURL, Postman dan automated test. Simulasi exception bukan pengujian gangguan infrastruktur production.

## 2. Standar domain (DRAFT)
Konvensi berikut dipertahankan dari rancangan awal dan berlaku sebagai usulan untuk modul bisnis, bukan bukti implementasi.
- ID integer positif, JSON snake_case; tanggal YYYY-MM-DD, timestamp ISO 8601. WIB (Asia/Jakarta); rentang tanggal inklusif.
- Nominal IDR memakai string desimal dua digit (contoh "150000.00"), DB DECIMAL(15,2); FE parsing sebagai decimal/integer minor units, bukan floating point. Input nominal juga string; order_amount dan amount positif, tip_amount nonnegatif default "0.00". net_income boleh negatif.
- Field description/notes opsional nullable. PUT mengganti field wajib; PATCH profile mengubah name. Field ID pemilik diambil dari token, tidak boleh dikirim klien.
- Semua list memakai page (default 1), per_page (default 20, maksimal 100), urut terbaru kemudian id menurun; kategori urut nama. List kosong data [] dan meta total 0, from/to null, last_page minimal 1.
- Filter start_date/end_date inklusif; jika keduanya ada, start_date tidak boleh melebihi end_date.
- Semua CRUD milik pengguna; resource pengguna lain dikembalikan 404. 403 untuk aksi yang tidak diizinkan; 401 untuk token tidak valid/kedaluwarsa.
- Login/register mengembalikan token baru (usulan masa berlaku 30 hari), logout mencabut token yang sedang dipakai. Register wajib password_confirmation; password minimal 8 karakter, maksimal 72 byte (validasi BE). Login kredensial salah 401. Change password memerlukan current_password; usulan cabut semua token, FE login kembali. Token expiry mengharuskan login ulang; tidak ada refresh token pada v1.
- Rate limiting direncanakan untuk login/register dan endpoint lain. 429 dapat disertai Retry-After.
- Tidak ada pagination pada objek detail, dashboard atau report.

## 3. Envelope response
**IMPLEMENTED LOCAL — fondasi:** ApiResponse Helper dan global exception handling telah diuji. Endpoint `/test` adalah pengecualian kompatibilitas yang memakai response mentah message/version; `/up` menggunakan respons bawaan Laravel. Endpoint `/health` menggunakan envelope standar. Semua endpoint bisnis DRAFT dirancang menggunakan envelope yang sama.

- Success: `success: true`, `message` string, `data` dapat berupa objek, array, atau null sesuai endpoint.
- Error: `success: false`, `message` string, `data: null`; `errors` bersifat opsional dan berbentuk objek (khusus validasi berisi array pesan per field).
- Pagination helper: `data` array, `meta` berisi current_page, per_page, total, last_page, from, to. Default/batas pagination modul bisnis masih DRAFT.
- FE menggunakan HTTP status dan struktur response, bukan mengandalkan teks message generik untuk logika bisnis. Contoh pesan pada endpoint bisnis bukan literal final.
- Request preflight CORS yang berhasil dapat menghasilkan HTTP 204 dengan body kosong; tidak menggunakan envelope JSON.
- Error internal tidak menampilkan stack trace atau rincian database kepada client. Header relevan seperti Allow, Retry-After dan rate limit dipertahankan jika tersedia; kebijakan rate limiting bisnis masih DRAFT.


Success 200/201:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1
  }
}
```

Error 404:
 ```json
{
  "success": false,
  "message": "Data tidak ditemukan",
  "data": null
}
```

Validation 422:
 ```json
{
  "success": false,
  "message": "Validasi gagal",
  "data": null,
  "errors": {
    "email": [
      "Email wajib diisi."
    ]
  }
}
```

List pagination:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 0,
    "last_page": 1,
    "from": null,
    "to": null
  }
}
```

| HTTP | Arti |
|---|---|
| 200 | GET, update, logout, delete (data null) |
| 201 | Create/register (modul bisnis DRAFT) |
| 204 | Preflight CORS, tanpa body |
| 400 | Bad request |
| 401 | Belum terautentikasi/kredensial salah |
| 403 | Aksi dilarang |
| 404 | Tidak ditemukan/bukan milik user (aturan ownership bisnis DRAFT) |
| 405 | HTTP method tidak diizinkan |
| 419 | Permintaan terkait sesi/CSRF tidak valid, jika relevan |
| 422 | Validasi input |
| 429 | Rate limit (kebijakan limit per endpoint masih DRAFT) |
| 500 | Kesalahan internal, tanpa stack trace |
| 503 | Health check gagal |

### 3.1 CORS (IMPLEMENTED LOCAL)

| Konfigurasi | Nilai lokal |
|---|---|
| Paths | `api/*` |
| Allowed origins | `http://localhost:3000`, `http://127.0.0.1:3000` |
| Allowed methods | GET, HEAD, POST, PUT, PATCH, DELETE, OPTIONS |
| Allowed headers | Accept, Authorization, Content-Type |
| Exposed headers | Retry-After, X-RateLimit-Limit, X-RateLimit-Remaining, X-RateLimit-Reset |
| Max age | 600 detik |
| Supports credentials | false |
| Allowed origin patterns | kosong |

Allowed origins berasal dari konfigurasi `CORS_ALLOWED_ORIGINS` (daftar origin dipisahkan koma). Production harus memakai origin web yang benar bila diperlukan; jangan menggunakan wildcard sebagai pengganti whitelist. Flutter Android native tidak tunduk pada kebijakan CORS browser. CORS bukan pengganti autentikasi atau otorisasi. Origin yang tidak diizinkan tidak memperoleh header Access-Control-Allow-Origin; respons HTTP belum tentu 403. Preflight browser memakai OPTIONS; ini bukan endpoint bisnis tambahan. Automated test menggunakan origin khusus pengujian; production belum diuji.

## 4. Daftar endpoint
Semua path pada tabel modul relatif terhadap base URL /api/v1. Total 35 operasi v1: 2 IMPLEMENTED LOCAL dan 33 DRAFT. GET /up merupakan health check terpisah di root server (bukan operasi v1).

### 00 - System

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/test` | Public | 200 | IMPLEMENTED LOCAL |
| GET | `/health` | Public | 200 | IMPLEMENTED LOCAL |

### 01 - Authentication

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| POST | `/auth/register` | Public | 201 | DRAFT |
| POST | `/auth/login` | Public | 200 | DRAFT |
| POST | `/auth/logout` | Bearer | 200 | DRAFT |

### 02 - Profile & Settings

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/profile` | Bearer | 200 | DRAFT |
| PATCH | `/profile` | Bearer | 200 | DRAFT |
| PUT | `/profile/password` | Bearer | 200 | DRAFT |
| GET | `/settings/notifications` | Bearer | 200 | DRAFT |
| PUT | `/settings/notifications` | Bearer | 200 | DRAFT |

### 03 - Dashboard

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/dashboard` | Bearer | 200 | DRAFT |

### 04 - Income Tracker

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/incomes` | Bearer | 200 | DRAFT |
| POST | `/incomes` | Bearer | 201 | DRAFT |
| GET | `/incomes/{id}` | Bearer | 200 | DRAFT |
| PUT | `/incomes/{id}` | Bearer | 200 | DRAFT |
| DELETE | `/incomes/{id}` | Bearer | 200 | DRAFT |

### 05 - Expense Tracker

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/expense-categories` | Bearer | 200 | DRAFT |
| GET | `/expenses` | Bearer | 200 | DRAFT |
| POST | `/expenses` | Bearer | 201 | DRAFT |
| GET | `/expenses/{id}` | Bearer | 200 | DRAFT |
| PUT | `/expenses/{id}` | Bearer | 200 | DRAFT |
| DELETE | `/expenses/{id}` | Bearer | 200 | DRAFT |

### 06 - Vehicle Management

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/vehicles` | Bearer | 200 | DRAFT |
| POST | `/vehicles` | Bearer | 201 | DRAFT |
| GET | `/vehicles/{id}` | Bearer | 200 | DRAFT |
| PUT | `/vehicles/{id}` | Bearer | 200 | DRAFT |
| DELETE | `/vehicles/{id}` | Bearer | 200 | DRAFT |

### 07 - Service Reminder

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/service-reminders` | Bearer | 200 | DRAFT |
| POST | `/service-reminders` | Bearer | 201 | DRAFT |
| GET | `/service-reminders/{id}` | Bearer | 200 | DRAFT |
| PUT | `/service-reminders/{id}` | Bearer | 200 | DRAFT |
| DELETE | `/service-reminders/{id}` | Bearer | 200 | DRAFT |
| POST | `/service-reminders/{id}/complete` | Bearer | 200 | DRAFT |
| GET | `/service-reminders/{id}/history` | Bearer | 200 | DRAFT |

### 08 - Financial Report

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/reports` | Bearer | 200 | DRAFT |

## 5. Detail request dan response
Contoh bisnis berikut sintetis dan tetap DRAFT. Skema lengkap rancangan terdapat di OpenAPI paket awal, yang masih harus disinkronkan dalam tahap berikutnya. Contoh /test dan /health mengikuti respons lokal yang telah dikonfirmasi.

### GET /test — API Version Test [IMPLEMENTED LOCAL]
Response 200:
 ```json
{
  "message": "RIDEON API v1 is running",
  "version": "v1"
}
```

### GET /health — Health Check [IMPLEMENTED LOCAL]

- Route name: `api.v1.health`; controller: `App\Http\Controllers\Api\V1\SystemController@health`.
- Public, tanpa Bearer Token dan tanpa request body. Pemeriksaan menjalankan `DB::select('SELECT 1')`, tidak mengubah data.
- Exception saat pemeriksaan dilaporkan melalui mekanisme Laravel, tetapi detail internal tidak disertakan pada response.

Response 200:

```json
{
  "success": true,
  "message": "RIDEON API berjalan dengan baik",
  "data": {
    "status": "ok",
    "version": "v1"
  }
}
```

Response 503 (simulasi kegagalan database telah diuji):

```json
{
  "success": false,
  "message": "Layanan sementara tidak tersedia",
  "data": null
}
```

Response 405 (misalnya POST /health):

```json
{
  "success": false,
  "message": "HTTP method tidak diizinkan",
  "data": null
}
```

### GET /up — Laravel Health Check [IMPLEMENTED LOCAL, DI LUAR API V1]

URL lokal: `http://127.0.0.1:8000/up`. Status 200 telah dikonfirmasi pada kondisi normal. Endpoint bawaan Laravel ini tidak wajib menggunakan envelope JSON dan tidak menggantikan pemeriksaan database RIDEON di /api/v1/health. FE yang memerlukan status API RIDEON menggunakan /api/v1/health.

### POST /auth/register — Register [DRAFT]
Request JSON:
 ```json
{
  "name": "Samshi",
  "email": "driver@example.com",
  "password": "EXAMPLE_PASSWORD_ONLY",
  "password_confirmation": "EXAMPLE_PASSWORD_ONLY",
  "device_name": "RIDEON Android"
}
```
Response 201:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "user": {
      "id": 1,
      "name": "Samshi",
      "email": "driver@example.com"
    },
    "token": "PLACEHOLDER_NOT_A_REAL_TOKEN",
    "token_type": "Bearer",
    "expires_at": "2027-01-21T21:00:00+07:00"
  }
}
```

### POST /auth/login — Login [DRAFT]
Request JSON:
 ```json
{
  "email": "driver@example.com",
  "password": "EXAMPLE_PASSWORD_ONLY",
  "device_name": "RIDEON Android"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "user": {
      "id": 1,
      "name": "Samshi",
      "email": "driver@example.com"
    },
    "token": "PLACEHOLDER_NOT_A_REAL_TOKEN",
    "token_type": "Bearer",
    "expires_at": "2027-01-21T21:00:00+07:00"
  }
}
```

### POST /auth/logout — Logout [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /profile — Get Profile [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "name": "Samshi",
    "email": "driver@example.com"
  }
}
```

### PATCH /profile — Update Profile [DRAFT]
Request JSON:
 ```json
{
  "name": "Samshi"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "name": "Samshi",
    "email": "driver@example.com"
  }
}
```

### PUT /profile/password — Change Password [DRAFT]
Request JSON:
 ```json
{
  "current_password": "EXAMPLE_PASSWORD_ONLY",
  "password": "EXAMPLE_PASSWORD_ONLY",
  "password_confirmation": "EXAMPLE_PASSWORD_ONLY"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /settings/notifications — Get Notification Settings [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "service_reminder_enabled": true,
    "remind_before_days": 7
  }
}
```

### PUT /settings/notifications — Update Notification Settings [DRAFT]
Request JSON:
 ```json
{
  "service_reminder_enabled": true,
  "remind_before_days": 7
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "service_reminder_enabled": true,
    "remind_before_days": 7
  }
}
```

### GET /dashboard — Dashboard [DRAFT]
Query: `start_date` (opsional), `end_date` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "start_date": "2026-12-22",
    "end_date": "2026-12-22",
    "total_order_income": "150000.00",
    "total_tip": "15000.00",
    "total_income": "165000.00",
    "total_expense": "35000.00",
    "net_income": "130000.00",
    "weekly_series": [
      {
        "date": "2026-12-16",
        "total_income": "0.00",
        "total_expense": "0.00",
        "net_income": "0.00"
      },
      {
        "date": "2026-12-17",
        "total_income": "0.00",
        "total_expense": "0.00",
        "net_income": "0.00"
      },
      {
        "date": "2026-12-18",
        "total_income": "0.00",
        "total_expense": "0.00",
        "net_income": "0.00"
      },
      {
        "date": "2026-12-19",
        "total_income": "0.00",
        "total_expense": "0.00",
        "net_income": "0.00"
      },
      {
        "date": "2026-12-20",
        "total_income": "0.00",
        "total_expense": "0.00",
        "net_income": "0.00"
      },
      {
        "date": "2026-12-21",
        "total_income": "0.00",
        "total_expense": "0.00",
        "net_income": "0.00"
      },
      {
        "date": "2026-12-22",
        "total_income": "165000.00",
        "total_expense": "35000.00",
        "net_income": "130000.00"
      }
    ],
    "recent_transactions": [
      {
        "id": 1,
        "type": "income",
        "date": "2026-12-22",
        "amount": "165000.00",
        "description": "Catatan contoh"
      }
    ],
    "next_service": null
  }
}
```

### GET /incomes — List Income [DRAFT]
Query: `page` (opsional), `per_page` (opsional), `start_date` (opsional), `end_date` (opsional), `platform` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [
    {
      "id": 1,
      "platform": "shopeefood",
      "order_amount": "150000.00",
      "tip_amount": "15000.00",
      "income_date": "2026-12-22",
      "description": "Catatan contoh",
      "total_amount": "165000.00"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

### POST /incomes — Create Income [DRAFT]
Request JSON:
 ```json
{
  "platform": "shopeefood",
  "order_amount": "150000.00",
  "tip_amount": "15000.00",
  "income_date": "2026-12-22",
  "description": "Catatan contoh"
}
```
Response 201:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "platform": "shopeefood",
    "order_amount": "150000.00",
    "tip_amount": "15000.00",
    "income_date": "2026-12-22",
    "description": "Catatan contoh",
    "total_amount": "165000.00"
  }
}
```

### GET /incomes/{id} — Get Income [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "platform": "shopeefood",
    "order_amount": "150000.00",
    "tip_amount": "15000.00",
    "income_date": "2026-12-22",
    "description": "Catatan contoh",
    "total_amount": "165000.00"
  }
}
```

### PUT /incomes/{id} — Update Income [DRAFT]
Request JSON:
 ```json
{
  "platform": "shopeefood",
  "order_amount": "150000.00",
  "tip_amount": "15000.00",
  "income_date": "2026-12-22",
  "description": "Catatan contoh"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "platform": "shopeefood",
    "order_amount": "150000.00",
    "tip_amount": "15000.00",
    "income_date": "2026-12-22",
    "description": "Catatan contoh",
    "total_amount": "165000.00"
  }
}
```

### DELETE /incomes/{id} — Delete Income [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /expense-categories — List Expense Categories [DRAFT]
Query: `page` (opsional), `per_page` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [
    {
      "id": 1,
      "name": "Bensin",
      "slug": "fuel"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

### GET /expenses — List Expense [DRAFT]
Query: `page` (opsional), `per_page` (opsional), `start_date` (opsional), `end_date` (opsional), `category_id` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [
    {
      "id": 1,
      "category_id": 1,
      "amount": "35000.00",
      "expense_date": "2026-12-22",
      "description": "Catatan contoh",
      "category": {
        "id": 1,
        "name": "Bensin",
        "slug": "fuel"
      }
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

### POST /expenses — Create Expense [DRAFT]
Request JSON:
 ```json
{
  "category_id": 1,
  "amount": "35000.00",
  "expense_date": "2026-12-22",
  "description": "Catatan contoh"
}
```
Response 201:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "category_id": 1,
    "amount": "35000.00",
    "expense_date": "2026-12-22",
    "description": "Catatan contoh",
    "category": {
      "id": 1,
      "name": "Bensin",
      "slug": "fuel"
    }
  }
}
```

### GET /expenses/{id} — Get Expense [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "category_id": 1,
    "amount": "35000.00",
    "expense_date": "2026-12-22",
    "description": "Catatan contoh",
    "category": {
      "id": 1,
      "name": "Bensin",
      "slug": "fuel"
    }
  }
}
```

### PUT /expenses/{id} — Update Expense [DRAFT]
Request JSON:
 ```json
{
  "category_id": 1,
  "amount": "35000.00",
  "expense_date": "2026-12-22",
  "description": "Catatan contoh"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "category_id": 1,
    "amount": "35000.00",
    "expense_date": "2026-12-22",
    "description": "Catatan contoh",
    "category": {
      "id": 1,
      "name": "Bensin",
      "slug": "fuel"
    }
  }
}
```

### DELETE /expenses/{id} — Delete Expense [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /vehicles — List Vehicle [DRAFT]
Query: `page` (opsional), `per_page` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [
    {
      "id": 1,
      "brand": "Honda",
      "model": "Beat",
      "plate_number": "D 0000 XX",
      "production_year": 2023
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

### POST /vehicles — Create Vehicle [DRAFT]
Request JSON:
 ```json
{
  "brand": "Honda",
  "model": "Beat",
  "plate_number": "D 0000 XX",
  "production_year": 2023
}
```
Response 201:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "brand": "Honda",
    "model": "Beat",
    "plate_number": "D 0000 XX",
    "production_year": 2023
  }
}
```

### GET /vehicles/{id} — Get Vehicle [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "brand": "Honda",
    "model": "Beat",
    "plate_number": "D 0000 XX",
    "production_year": 2023
  }
}
```

### PUT /vehicles/{id} — Update Vehicle [DRAFT]
Request JSON:
 ```json
{
  "brand": "Honda",
  "model": "Beat",
  "plate_number": "D 0000 XX",
  "production_year": 2023
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "brand": "Honda",
    "model": "Beat",
    "plate_number": "D 0000 XX",
    "production_year": 2023
  }
}
```

### DELETE /vehicles/{id} — Delete Vehicle [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /service-reminders — List ServiceReminder [DRAFT]
Query: `page` (opsional), `per_page` (opsional), `vehicle_id` (opsional), `status` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [
    {
      "id": 1,
      "vehicle_id": 1,
      "service_type": "Ganti oli",
      "last_service_date": "2026-12-22",
      "interval_months": 3,
      "notes": "Catatan contoh",
      "next_service_date": "2027-03-22",
      "days_remaining": 90,
      "status": "upcoming"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

### POST /service-reminders — Create ServiceReminder [DRAFT]
Request JSON:
 ```json
{
  "vehicle_id": 1,
  "service_type": "Ganti oli",
  "last_service_date": "2026-12-22",
  "interval_months": 3,
  "notes": "Catatan contoh"
}
```
Response 201:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "vehicle_id": 1,
    "service_type": "Ganti oli",
    "last_service_date": "2026-12-22",
    "interval_months": 3,
    "notes": "Catatan contoh",
    "next_service_date": "2027-03-22",
    "days_remaining": 90,
    "status": "upcoming"
  }
}
```

### GET /service-reminders/{id} — Get ServiceReminder [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "vehicle_id": 1,
    "service_type": "Ganti oli",
    "last_service_date": "2026-12-22",
    "interval_months": 3,
    "notes": "Catatan contoh",
    "next_service_date": "2027-03-22",
    "days_remaining": 90,
    "status": "upcoming"
  }
}
```

### PUT /service-reminders/{id} — Update ServiceReminder [DRAFT]
Request JSON:
 ```json
{
  "vehicle_id": 1,
  "service_type": "Ganti oli",
  "last_service_date": "2026-12-22",
  "interval_months": 3,
  "notes": "Catatan contoh"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "vehicle_id": 1,
    "service_type": "Ganti oli",
    "last_service_date": "2026-12-22",
    "interval_months": 3,
    "notes": "Catatan contoh",
    "next_service_date": "2027-03-22",
    "days_remaining": 90,
    "status": "upcoming"
  }
}
```

### DELETE /service-reminders/{id} — Delete ServiceReminder [DRAFT]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### POST /service-reminders/{id}/complete — Complete Service [DRAFT]
Request JSON:
 ```json
{
  "service_date": "2026-12-22",
  "notes": "Catatan contoh"
}
```
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "id": 1,
    "vehicle_id": 1,
    "service_type": "Ganti oli",
    "last_service_date": "2026-12-22",
    "interval_months": 3,
    "notes": "Catatan contoh",
    "next_service_date": "2027-03-22",
    "days_remaining": 90,
    "status": "upcoming"
  }
}
```

### GET /service-reminders/{id}/history — Service History [DRAFT]
Query: `page` (opsional), `per_page` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Data berhasil diambil",
  "data": [
    {
      "id": 1,
      "service_reminder_id": 1,
      "vehicle_id": 1,
      "service_date": "2026-12-22",
      "notes": "Catatan contoh"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "last_page": 1,
    "from": 1,
    "to": 1
  }
}
```

### GET /reports — Financial Report [DRAFT]
Query: `period` (wajib), `date` (opsional), `start_date` (opsional), `end_date` (opsional).
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "period": "daily",
    "start_date": "2026-12-22",
    "end_date": "2026-12-22",
    "total_order_income": "150000.00",
    "total_tip": "15000.00",
    "total_income": "165000.00",
    "total_expense": "35000.00",
    "net_income": "130000.00",
    "series": [
      {
        "date": "2026-12-22",
        "total_income": "165000.00",
        "total_expense": "35000.00",
        "net_income": "130000.00"
      }
    ]
  }
}
```

## 6. Logika bisnis (DRAFT)
Seluruh aturan di bagian ini dipertahankan dari rancangan awal dan belum diverifikasi sebagai implementasi fitur bisnis.
- Income: total_amount = order_amount + tip_amount. Tip dicatat terpisah pada baris income, bukan tabel sendiri untuk v1.
- Expense: kategori referensi global dari expense_categories, request category_id, response category object.
- Service reminder: last_service_date + interval_months (1–60), gunakan penambahan bulan tanpa overflow (31 Januari + 1 bulan menjadi akhir Februari). days_remaining = selisih hari kalender WIB (boleh negatif); overdue < 0, due_today = 0, due_soon = 1 sampai remind_before_days, upcoming di atas batas. Default 7 hari. Perhitungan server menjadi sumber kebenaran. Complete mencatat riwayat dan menggeser jadwal dalam satu transaksi; service_date tidak boleh lebih awal dari last_service_date atau lebih besar dari hari ini. Riwayat tidak dibuat otomatis dari pengingat awal. Flutter menjalankan local notification berdasarkan jadwal dan preferensi.
- Report: period=daily/weekly/monthly menggunakan date (default hari ini WIB), minggu Senin–Minggu, bulan kalender; custom wajib start_date/end_date dan abaikan date. Untuk period lain abaikan start_date/end_date atau gunakan period custom. series per hari, termasuk tanggal tanpa transaksi dengan nilai "0.00". total_income = total_order_income + total_tip; net_income = total_income - total_expense.
- Dashboard: start_date/end_date default keduanya hari ini; jika salah satu diberikan, keduanya wajib. weekly_series 7 hari kalender berakhir pada end_date, recent_transactions maksimal 5 dalam rentang yang dipilih; next_service adalah jadwal terdekat termasuk overdue dan null jika tidak ada. Semua agregasi dihitung dari data pemilik, bukan dari tabel laporan terpisah.
- Vehicle: usulan penghapusan ditolak 422 jika masih punya pengingat/riwayat; penghapusan reminder dengan riwayat juga ditolak 422 (hindari hilangnya riwayat).
- Notification settings: disimpan per user, service_reminder_enabled default true, remind_before_days default 7. Tema Flutter disimpan lokal.

## 7. Keputusan DRAFT yang perlu disetujui FE dan BE
Draft sebelumnya memakai angka JSON untuk nominal, category string, dan variasi endpoint /services serta /reports/daily. Paket ini mengusulkan kontrak tunggal: nominal string desimal, category_id, /service-reminders dan /reports?period=..., PATCH /profile. Jangan mengembangkan dua versi endpoint sekaligus. Konfirmasi juga enum platform, masa berlaku token, status due_today, default filter, dan batas pagination. Perubahan kontrak harus diperbarui pada Markdown, OpenAPI, dan Postman bersama-sama.


## 8. Riwayat revisi dan tindak lanjut

| Revisi | Tanggal | Ringkasan |
|---|---|---|
| 1.0.0-draft | 22 Desember 2026 | Rancangan awal FE/BE. |
| 1.0.0-architecture | 28 Desember 2026 | Menyelaraskan status /test, /health, /up; envelope, CORS, HTTP 405/503 dan baseline 32 automated test cases. Seluruh 33 operasi bisnis tetap DRAFT. |

- Tahap 3.13.3: sinkronisasi Database Schema; migration bisnis belum diimplementasikan.
- Tahap 3.13.4: sinkronisasi dan validasi OpenAPI.
- Tahap 3.13.5: sinkronisasi Postman Collection dan environment; kosongkan token, password dan nilai rahasia.
- Tahap 3.13.6–3.13.7: validasi lintas artefak dan handoff FE.
- Production deployment, konfigurasi origin production, pengujian jaringan/timeouts dan integrasi FE aktual masih PLANNED.

Revisi ini adalah baseline dokumentasi arsitektur yang diajukan untuk acceptance Tahap 3.13.2, bukan persetujuan final terhadap seluruh endpoint bisnis. Perubahan kontrak selanjutnya harus diselaraskan pada Markdown, OpenAPI dan Postman.
