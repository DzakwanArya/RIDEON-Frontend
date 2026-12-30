# RIDEON — API Contract v1
**Revisi dokumen:** 1.0.0-production | **Tanggal:** 29 Desember 2026 | **API:** v1 | **Status:** Backend production online; frontend integration pending

## 1. Status dan cara penggunaan
Stack: Laravel 12, MySQL, Laravel Sanctum, Flutter/Dio. Dokumen ini menyelaraskan kontrak dengan implementasi lokal hingga Paket 6.2. Hasil dilaporkan pengembang backend: 75 automated tests dan 534 assertions, 35/35 operasi v1, 87/87 PHP syntax, 16/16 MySQL runtime smoke tests. Deployment Railway berhasil dengan 20/20 production smoke tests. Integrasi FE aktual masih pending.

| Label | Arti |
|---|---|
| IMPLEMENTED LOCAL | Endpoint tersedia dan telah dilaporkan berhasil diuji pada lingkungan lokal. |
| OPEN | Keputusan yang belum disepakati atau fitur di luar implementasi saat ini. |
| PLANNED | Pekerjaan mendatang, belum diverifikasi. |

Fondasi arsitektur yang sudah dikonfirmasi: API versioning, Sanctum foundation, API Response Helper, global exception handling, HTTP status code, request validation, CORS, dan System Health Check. Register/login/logout dan endpoint private telah diimplementasikan dan diuji lokal.

- Postman lokal: `http://127.0.0.1:8000/api/v1`.
- Android Emulator: `http://10.0.2.2:8000/api/v1` (server lokal berjalan dan dapat diakses emulator).
- Production (ONLINE): https://rideon-backend-production.up.railway.app/api/v1
- Header `Accept: application/json`; request dengan body JSON: `Content-Type: application/json`.
- Untuk endpoint bisnis private: `Authorization: Bearer <token>`. Token Sanctum personal access token, bukan JWT; simpan dengan Flutter Secure Storage, jangan log atau commit.
- `GET /api/v1/test` dan `GET /api/v1/health` bersifat public. `GET /up` adalah health check Laravel di luar prefix v1 dan bukan bagian dari envelope kontrak v1.
- OpenAPI, Postman Collection, environment dan Database Schema paket ini menggunakan revisi 1.0.0-production. Production URL sudah tersedia; contoh response sintetis bukan capture server.
- Gunakan contoh untuk memahami kontrak; status implementasi tidak berarti hasil end-to-end FE sudah diverifikasi. Semua token/password contoh adalah placeholder; jangan memasukkan secret asli ke dokumen, Postman export atau repository.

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

### 1.2 Functional baseline (29 Desember 2026)

| Test suite | Hasil |
|---|---:|
| Architecture baseline | 32/32 |
| BusinessModelTest | 5/5 |
| AuthenticationApiTest | 7/7 |
| FinancialTransactionTest | 9/9 |
| VehicleServiceApiTest | 11/11 |
| DashboardReportApiTest | 9/9 |
| Laravel example tests | 2/2 |
| **Full regression** | **75/75 (534 assertions)** |
| MySQL runtime smoke tests | 16/16 |
| PHP syntax | 87/87 |
| Domain tables / seed categories | 9/9 dan 6/6 |

## 2. Standar domain (IMPLEMENTED LOCAL)
Konvensi berikut mencerminkan implementasi lokal yang dilaporkan BE.
- ID integer positif, JSON snake_case; tanggal YYYY-MM-DD, timestamp ISO 8601. WIB (Asia/Jakarta); rentang tanggal inklusif.
- Nominal IDR memakai string desimal dua digit (contoh "150000.00"), DB DECIMAL(15,2); FE parsing sebagai decimal/integer minor units, bukan floating point. Input nominal juga string; order_amount dan amount positif, tip_amount nonnegatif default "0.00". net_income boleh negatif.
- Field description/notes opsional nullable. PUT mengganti field wajib; field opsional yang tidak dikirim dipertahankan ketika update (termasuk tip), null dapat mengosongkan field nullable. PATCH profile mengubah name. Field ID pemilik diambil dari token, tidak boleh dikirim klien.
- Semua list memakai page (default 1), per_page (default 20, maksimal 100), urut tanggal transaksi menurun kemudian id menurun; kendaraan urut id menurun, pengingat urut next_service_date menurun kemudian id menurun, riwayat urut service_date menurun kemudian id menurun; kategori urut nama lalu id. List kosong data [] dan meta total 0, from/to null, last_page minimal 1.
- Filter start_date/end_date inklusif; jika keduanya ada, start_date tidak boleh melebihi end_date.
- Semua CRUD milik pengguna; akses detail resource pengguna lain dikembalikan 404. Referensi vehicle_id yang tidak valid bagi akun saat membuat/mengubah pengingat ditolak 422. 403 untuk aksi yang tidak diizinkan; 401 untuk token tidak valid/kedaluwarsa.
- Login/register mengembalikan token baru (masa berlaku 30 hari), logout mencabut token yang sedang dipakai. Register wajib password_confirmation; password minimal 8 karakter, maksimal 72 byte (validasi BE). Login kredensial salah 401. Change password memerlukan current_password; mencabut semua token, FE login kembali. Token expiry mengharuskan login ulang; tidak ada refresh token pada v1.
- Login dan register menggunakan throttle 5 request per menit. Kebijakan rate limiting global/production masih OPEN; 429 dapat disertai Retry-After.
- Tidak ada pagination pada objek detail, dashboard atau report.

## 3. Envelope response
**IMPLEMENTED LOCAL — fondasi:** ApiResponse Helper dan global exception handling telah diuji. Endpoint `/test` adalah pengecualian kompatibilitas yang memakai response mentah message/version; `/up` menggunakan respons bawaan Laravel. Endpoint `/health` menggunakan envelope standar. Semua endpoint bisnis menggunakan envelope yang sama.

- Success: `success: true`, `message` string, `data` dapat berupa objek, array, atau null sesuai endpoint.
- Error: `success: false`, `message` string, `data: null`; `errors` bersifat opsional dan berbentuk objek (khusus validasi berisi array pesan per field).
- Pagination helper: `data` array, `meta` berisi current_page, per_page, total, last_page, from, to. Default/batas pagination diterapkan pada endpoint list.
- FE menggunakan HTTP status dan struktur response, bukan mengandalkan teks message generik untuk logika bisnis. Contoh pesan pada endpoint bisnis bukan literal final.
- Request preflight CORS yang berhasil dapat menghasilkan HTTP 204 dengan body kosong; tidak menggunakan envelope JSON.
- Error internal tidak menampilkan stack trace atau rincian database kepada client. Header relevan seperti Allow, Retry-After dan rate limit dipertahankan jika tersedia; kebijakan rate limiting global masih OPEN.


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
| 201 | Create/register |
| 204 | Preflight CORS, tanpa body |
| 400 | Bad request |
| 401 | Belum terautentikasi/kredensial salah |
| 403 | Aksi dilarang |
| 404 | Tidak ditemukan/bukan milik user |
| 405 | HTTP method tidak diizinkan |
| 419 | Permintaan terkait sesi/CSRF tidak valid, jika relevan |
| 422 | Validasi input |
| 429 | Rate limit |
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
Semua path pada tabel modul relatif terhadap base URL /api/v1. Total 35 operasi v1: 35 IMPLEMENTED LOCAL. GET /up merupakan health check terpisah di root server (bukan operasi v1).

### 00 - System

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/test` | Public | 200 | IMPLEMENTED LOCAL |
| GET | `/health` | Public | 200 | IMPLEMENTED LOCAL |

### 01 - Authentication

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| POST | `/auth/register` | Public | 201 | IMPLEMENTED LOCAL |
| POST | `/auth/login` | Public | 200 | IMPLEMENTED LOCAL |
| POST | `/auth/logout` | Bearer | 200 | IMPLEMENTED LOCAL |

### 02 - Profile & Settings

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/profile` | Bearer | 200 | IMPLEMENTED LOCAL |
| PATCH | `/profile` | Bearer | 200 | IMPLEMENTED LOCAL |
| PUT | `/profile/password` | Bearer | 200 | IMPLEMENTED LOCAL |
| GET | `/settings/notifications` | Bearer | 200 | IMPLEMENTED LOCAL |
| PUT | `/settings/notifications` | Bearer | 200 | IMPLEMENTED LOCAL |

### 03 - Dashboard

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/dashboard` | Bearer | 200 | IMPLEMENTED LOCAL |

### 04 - Income Tracker

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/incomes` | Bearer | 200 | IMPLEMENTED LOCAL |
| POST | `/incomes` | Bearer | 201 | IMPLEMENTED LOCAL |
| GET | `/incomes/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| PUT | `/incomes/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| DELETE | `/incomes/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |

### 05 - Expense Tracker

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/expense-categories` | Bearer | 200 | IMPLEMENTED LOCAL |
| GET | `/expenses` | Bearer | 200 | IMPLEMENTED LOCAL |
| POST | `/expenses` | Bearer | 201 | IMPLEMENTED LOCAL |
| GET | `/expenses/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| PUT | `/expenses/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| DELETE | `/expenses/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |

### 06 - Vehicle Management

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/vehicles` | Bearer | 200 | IMPLEMENTED LOCAL |
| POST | `/vehicles` | Bearer | 201 | IMPLEMENTED LOCAL |
| GET | `/vehicles/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| PUT | `/vehicles/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| DELETE | `/vehicles/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |

### 07 - Service Reminder

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/service-reminders` | Bearer | 200 | IMPLEMENTED LOCAL |
| POST | `/service-reminders` | Bearer | 201 | IMPLEMENTED LOCAL |
| GET | `/service-reminders/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| PUT | `/service-reminders/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| DELETE | `/service-reminders/{id}` | Bearer | 200 | IMPLEMENTED LOCAL |
| POST | `/service-reminders/{id}/complete` | Bearer | 200 | IMPLEMENTED LOCAL |
| GET | `/service-reminders/{id}/history` | Bearer | 200 | IMPLEMENTED LOCAL |

### 08 - Financial Report

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/reports` | Bearer | 200 | IMPLEMENTED LOCAL |

## 5. Detail request dan response
Contoh bisnis berikut sintetis. Skema lengkap terdapat di OpenAPI revisi 1.0.0-production. Contoh /test dan /health mengikuti respons lokal yang telah dikonfirmasi.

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

### POST /auth/register — Register [IMPLEMENTED LOCAL]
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

### POST /auth/login — Login [IMPLEMENTED LOCAL]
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

### POST /auth/logout — Logout [IMPLEMENTED LOCAL]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /profile — Get Profile [IMPLEMENTED LOCAL]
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

### PATCH /profile — Update Profile [IMPLEMENTED LOCAL]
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

### PUT /profile/password — Change Password [IMPLEMENTED LOCAL]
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

### GET /settings/notifications — Get Notification Settings [IMPLEMENTED LOCAL]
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

### PUT /settings/notifications — Update Notification Settings [IMPLEMENTED LOCAL]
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

### GET /dashboard — Dashboard [IMPLEMENTED LOCAL]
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

### GET /incomes — List Income [IMPLEMENTED LOCAL]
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

### POST /incomes — Create Income [IMPLEMENTED LOCAL]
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

### GET /incomes/{id} — Get Income [IMPLEMENTED LOCAL]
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

### PUT /incomes/{id} — Update Income [IMPLEMENTED LOCAL]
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

### DELETE /incomes/{id} — Delete Income [IMPLEMENTED LOCAL]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /expense-categories — List Expense Categories [IMPLEMENTED LOCAL]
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

### GET /expenses — List Expense [IMPLEMENTED LOCAL]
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

### POST /expenses — Create Expense [IMPLEMENTED LOCAL]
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

### GET /expenses/{id} — Get Expense [IMPLEMENTED LOCAL]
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

### PUT /expenses/{id} — Update Expense [IMPLEMENTED LOCAL]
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

### DELETE /expenses/{id} — Delete Expense [IMPLEMENTED LOCAL]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /vehicles — List Vehicle [IMPLEMENTED LOCAL]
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

### POST /vehicles — Create Vehicle [IMPLEMENTED LOCAL]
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

### GET /vehicles/{id} — Get Vehicle [IMPLEMENTED LOCAL]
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

### PUT /vehicles/{id} — Update Vehicle [IMPLEMENTED LOCAL]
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

### DELETE /vehicles/{id} — Delete Vehicle [IMPLEMENTED LOCAL]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /service-reminders — List ServiceReminder [IMPLEMENTED LOCAL]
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

### POST /service-reminders — Create ServiceReminder [IMPLEMENTED LOCAL]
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

### GET /service-reminders/{id} — Get ServiceReminder [IMPLEMENTED LOCAL]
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

### PUT /service-reminders/{id} — Update ServiceReminder [IMPLEMENTED LOCAL]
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

### DELETE /service-reminders/{id} — Delete ServiceReminder [IMPLEMENTED LOCAL]
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### POST /service-reminders/{id}/complete — Complete Service [IMPLEMENTED LOCAL]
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

### GET /service-reminders/{id}/history — Service History [IMPLEMENTED LOCAL]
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

### GET /reports — Financial Report [IMPLEMENTED LOCAL]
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

## 6. Logika bisnis (IMPLEMENTED LOCAL)
Aturan berikut diimplementasikan dan diuji secara lokal.
- Income: total_amount = order_amount + tip_amount. Tip dicatat terpisah pada baris income, bukan tabel sendiri untuk v1.
- Expense: kategori referensi global dari expense_categories, request category_id, response category object.
- Service reminder: last_service_date + interval_months (1–60), gunakan penambahan bulan tanpa overflow (31 Januari + 1 bulan menjadi akhir Februari). days_remaining = selisih hari kalender WIB (boleh negatif); overdue < 0, due_today = 0, due_soon = 1 sampai remind_before_days, upcoming di atas batas. Default 7 hari. Perhitungan server menjadi sumber kebenaran. Complete mencatat riwayat dan menggeser jadwal dalam satu transaksi; service_date tidak boleh lebih awal dari last_service_date atau lebih besar dari hari ini. Riwayat tidak dibuat otomatis dari pengingat awal. Notifikasi aktual pada perangkat merupakan tanggung jawab Flutter dan belum diverifikasi end-to-end. Tanggal servis terakhir tidak boleh melebihi hari ini; complete ulang pada tanggal yang sama ditolak 422. Pengingat dengan riwayat tidak boleh dipindah ke kendaraan lain atau diberi tanggal terakhir sebelum riwayat terbaru.
- Report: period=daily/weekly/monthly menggunakan date (default hari ini WIB), minggu Senin–Minggu, bulan kalender; custom wajib start_date/end_date dan abaikan date. Untuk period lain abaikan start_date/end_date atau gunakan period custom. series per hari, termasuk tanggal tanpa transaksi dengan nilai "0.00". total_income = total_order_income + total_tip; net_income = total_income - total_expense.
- Dashboard: start_date/end_date default keduanya hari ini; jika salah satu diberikan, keduanya wajib. weekly_series 7 hari kalender berakhir pada end_date, recent_transactions maksimal 5 dalam rentang yang dipilih; next_service adalah jadwal terdekat termasuk overdue dan null jika tidak ada. Semua agregasi dihitung dari data pemilik, bukan dari tabel laporan terpisah.
- Vehicle: penghapusan ditolak 422 jika masih punya pengingat/riwayat; penghapusan reminder dengan riwayat juga ditolak 422 (hindari hilangnya riwayat). Nomor polisi dinormalisasi uppercase, unik per akun; production_year 1900 sampai tahun berjalan apabila diisi. Tidak ada kendaraan utama pada schema v1.
- Notification settings: disimpan per user, service_reminder_enabled default true, remind_before_days default 7. Tema Flutter disimpan lokal.

## 7. Keputusan implementasi dan koordinasi FE/BE (OPEN)
Kontrak mempertahankan nominal string desimal, category_id, /service-reminders dan /reports?period=..., PATCH /profile. Perubahan yang perlu dikonfirmasi FE: batas rentang dashboard dan laporan custom maksimal 366 hari inklusif (422 bila lebih), pengamanan riwayat/duplicate complete, kebijakan PUT field opsional, token 30 hari dan throttle 5/menit. Kendaraan utama dan sinkronisasi offline belum dilaksanakan; backend menjadi sumber data transaksi. URL production tersedia. CORS web production dan integrasi aktual FE masih pending. Nominal recent_transactions dapat memiliki hingga 14 digit sebelum desimal untuk total income. Jangan menganggap revisi ini sebagai persetujuan FE.

## 8. Riwayat revisi dan tindak lanjut

| Revisi | Tanggal | Ringkasan |
|---|---|---|
| 1.0.0-draft | 22 Desember 2026 | Rancangan awal FE/BE. |
| 1.0.0-architecture | 28 Desember 2026 | Menyelaraskan status /test, /health, /up; envelope, CORS, HTTP 405/503 dan baseline 32 automated test cases. Seluruh 33 operasi bisnis tetap DRAFT. |

| 1.0.0-local | 29 Desember 2026 | 35/35 operasi v1 diimplementasikan; 75/75 automated tests (534 assertions), syntax 87/87, Pint PASS, 16/16 MySQL runtime smoke tests, rollback PASS. |

Production deployment, HTTPS dan 20/20 smoke tests berhasil. Konfigurasi origin web production dan integrasi FE aktual masih pending. MySQL runtime menggunakan HTTP Kernel Laravel, bukan koneksi jaringan eksternal. Kategori default 6/6 dan tabel domain 9/9 telah diverifikasi. Hasil pengujian dilaporkan pengembang BE; contoh dalam dokumen dan Postman tetap sintetis.

## 9. Production Deployment Verification

- Documentation revision: 1.0.0-production
- Deployment date: 29 Desember 2026
- Hosting: Railway
- PHP: 8.3.38
- Production API: https://rideon-backend-production.up.railway.app/api/v1
- System health: https://rideon-backend-production.up.railway.app/api/v1/health
- Public HTTPS: PASS
- Production smoke testing: 20/20 PASS
- Automated local testing: 75/75 PASS
- Assertions lokal: 534
- Production test failures: 0
- Expense category seeder: 6/6 PASS
- Authentication dan token revocation: PASS
- Dashboard dan laporan harian, mingguan, bulanan: PASS
- Currency calculation: PASS
- Frontend integration: PENDING
- Primary vehicle: PENDING JOINT APPROVAL

Sebanyak 35 operasi API telah diimplementasikan dan diuji lokal.
Production smoke test mencakup 20 skenario utama, bukan pengujian
production menyeluruh setiap operasi CRUD.

Backend mendukung beberapa kendaraan, tetapi primary vehicle,
offline write dan migrasi data dummy belum menjadi implementasi v1.

Notifikasi aktual pada perangkat dan CORS browser production
masih memerlukan verifikasi integrasi.

Hosting bergantung pada ketersediaan layanan dan kuota Railway.
