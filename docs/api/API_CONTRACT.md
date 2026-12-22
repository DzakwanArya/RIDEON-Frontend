# RIDEON — API Contract v1
**Versi:** 1.0.0-draft | **Tanggal:** 22 Desember 2026 | **Status:** Usulan untuk persetujuan FE dan BE

## 1. Status dan cara penggunaan
Laravel 12, MySQL, Laravel Sanctum (Bearer personal access token), Flutter/Dio. GET /api/v1/test telah dikonfirmasi berjalan lokal oleh pengembang BE pada tahap 3.5; dokumen ini tidak menguji server langsung. GET /up merupakan health check Laravel di luar kontrak v1. Semua endpoint bisnis dan /health di bawah adalah DRAFT, belum dijanjikan tersedia. Tidak ada deployment yang sudah dikonfirmasi.

- Postman lokal: `http://127.0.0.1:8000/api/v1`.
- Android Emulator: `http://10.0.2.2:8000/api/v1` (server lokal berjalan).
- Production: domain HTTPS ditentukan setelah deployment Railway/MySQL; jangan gunakan URL contoh sebagai domain sungguhan.
- Header `Accept: application/json`; request JSON: `Content-Type: application/json`.
- Endpoint private: `Authorization: Bearer <token>`. Token bukan JWT; simpan dengan Flutter Secure Storage, jangan log atau commit.
- Import `openapi.yaml` ke Swagger Editor/alat OpenAPI; import collection dan kedua environment ke Postman, pilih Local, isi test_password lokal saja. Request berlabel DRAFT belum dapat dites terhadap server sampai implementasi. Gunakan contoh respons sebagai mock FE, bukan bukti implementasi.

## 2. Standar kontrak (usulan)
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
Endpoint test lama adalah pengecualian sementara dan memakai response mentah message/version. Endpoint DRAFT memakai envelope konsisten:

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
| 401 | Belum terautentikasi/kredensial salah |
| 403 | Aksi dilarang |
| 404 | Tidak ditemukan/bukan milik user |
| 422 | Validasi input |
| 429 | Rate limit |
| 500 | Kesalahan internal, tanpa stack trace |
| 503 | Health check gagal |

## 4. Daftar endpoint
Semua path relatif terhadap base URL /api/v1.

### 00 - System

| Method | Path | Akses | HTTP sukses | Status |
|---|---|---|---|---|
| GET | `/test` | Public | 200 | IMPLEMENTED LOCAL |
| GET | `/health` | Public | 200 | DRAFT |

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
Contoh berikut sintetis. Skema lengkap terdapat di OpenAPI. Semua contoh endpoint selain test adalah draft.

### GET /test — API Version Test
Response 200:
 ```json
{
  "message": "RIDEON API v1 is running",
  "version": "v1"
}
```

### GET /health — Health Check
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": {
    "status": "ok",
    "version": "v1"
  }
}
```

### POST /auth/register — Register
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

### POST /auth/login — Login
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

### POST /auth/logout — Logout
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /profile — Get Profile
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

### PATCH /profile — Update Profile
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

### PUT /profile/password — Change Password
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

### GET /settings/notifications — Get Notification Settings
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

### PUT /settings/notifications — Update Notification Settings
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

### GET /dashboard — Dashboard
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

### GET /incomes — List Income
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

### POST /incomes — Create Income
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

### GET /incomes/{id} — Get Income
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

### PUT /incomes/{id} — Update Income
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

### DELETE /incomes/{id} — Delete Income
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /expense-categories — List Expense Categories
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

### GET /expenses — List Expense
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

### POST /expenses — Create Expense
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

### GET /expenses/{id} — Get Expense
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

### PUT /expenses/{id} — Update Expense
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

### DELETE /expenses/{id} — Delete Expense
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /vehicles — List Vehicle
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

### POST /vehicles — Create Vehicle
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

### GET /vehicles/{id} — Get Vehicle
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

### PUT /vehicles/{id} — Update Vehicle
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

### DELETE /vehicles/{id} — Delete Vehicle
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### GET /service-reminders — List ServiceReminder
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

### POST /service-reminders — Create ServiceReminder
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

### GET /service-reminders/{id} — Get ServiceReminder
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

### PUT /service-reminders/{id} — Update ServiceReminder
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

### DELETE /service-reminders/{id} — Delete ServiceReminder
Response 200:
 ```json
{
  "success": true,
  "message": "Berhasil",
  "data": null
}
```

### POST /service-reminders/{id}/complete — Complete Service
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

### GET /service-reminders/{id}/history — Service History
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

### GET /reports — Financial Report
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

## 6. Logika bisnis
- Income: total_amount = order_amount + tip_amount. Tip dicatat terpisah pada baris income, bukan tabel sendiri untuk v1.
- Expense: kategori referensi global dari expense_categories, request category_id, response category object.
- Service reminder: last_service_date + interval_months (1–60), gunakan penambahan bulan tanpa overflow (31 Januari + 1 bulan menjadi akhir Februari). days_remaining = selisih hari kalender WIB (boleh negatif); overdue < 0, due_today = 0, due_soon = 1 sampai remind_before_days, upcoming di atas batas. Default 7 hari. Perhitungan server menjadi sumber kebenaran. Complete mencatat riwayat dan menggeser jadwal dalam satu transaksi; service_date tidak boleh lebih awal dari last_service_date atau lebih besar dari hari ini. Riwayat tidak dibuat otomatis dari pengingat awal. Flutter menjalankan local notification berdasarkan jadwal dan preferensi.
- Report: period=daily/weekly/monthly menggunakan date (default hari ini WIB), minggu Senin–Minggu, bulan kalender; custom wajib start_date/end_date dan abaikan date. Untuk period lain abaikan start_date/end_date atau gunakan period custom. series per hari, termasuk tanggal tanpa transaksi dengan nilai "0.00". total_income = total_order_income + total_tip; net_income = total_income - total_expense.
- Dashboard: start_date/end_date default keduanya hari ini; jika salah satu diberikan, keduanya wajib. weekly_series 7 hari kalender berakhir pada end_date, recent_transactions maksimal 5 dalam rentang yang dipilih; next_service adalah jadwal terdekat termasuk overdue dan null jika tidak ada. Semua agregasi dihitung dari data pemilik, bukan dari tabel laporan terpisah.
- Vehicle: usulan penghapusan ditolak 422 jika masih punya pengingat/riwayat; penghapusan reminder dengan riwayat juga ditolak 422 (hindari hilangnya riwayat).
- Notification settings: disimpan per user, service_reminder_enabled default true, remind_before_days default 7. Tema Flutter disimpan lokal.

## 7. Keputusan yang perlu disetujui FE dan BE
Draft sebelumnya memakai angka JSON untuk nominal, category string, dan variasi endpoint /services serta /reports/daily. Paket ini mengusulkan kontrak tunggal: nominal string desimal, category_id, /service-reminders dan /reports?period=..., PATCH /profile. Jangan mengembangkan dua versi endpoint sekaligus. Konfirmasi juga enum platform, masa berlaku token, status due_today, default filter, dan batas pagination. Perubahan kontrak harus diperbarui pada Markdown, OpenAPI, dan Postman bersama-sama.
