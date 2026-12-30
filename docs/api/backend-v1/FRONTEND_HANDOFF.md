# RIDEON â€” Frontend Handoff v1

**Revisi dokumentasi:** 1.0.0-architecture
**Tanggal:** 28 Desember 2026
**Status:** BE documentation verified; siap diserahkan untuk review FE. Penerimaan FE dan final acceptance Tahap 3.13.7 belum dikonfirmasi.
**API version:** v1 | **Deployment:** PLANNED

## 1. Isi paket

Enam dokumen baseline di dalam folder `docs/` identik byte-for-byte dengan revisi yang telah diterima BE pada Tahap 3.13.6. File handoff ini merupakan panduan pengiriman di root ZIP, bukan file ketujuh yang wajib dimasukkan ke folder docs repository.

- `docs/API_CONTRACT.md` â€” sumber kontrak request, response, status endpoint dan aturan bisnis.
- `docs/DATABASE_SCHEMA.md` â€” rancangan ERD, data dictionary dan status tabel.
- `docs/openapi.yaml` â€” spesifikasi OpenAPI 3.0.3.
- `docs/postman/RIDEON.postman_collection.json` â€” 40 request dan test script.
- `docs/postman/RIDEON_Local.postman_environment.json` â€” environment lokal.
- `docs/postman/RIDEON_Production.postman_environment.json` â€” placeholder environment production.

## 2. Status yang dapat digunakan FE

| Method | Path | Auth | Status |
|---|---|---|---|
| GET | /up | Public | IMPLEMENTED LOCAL; di luar API v1, body mengikuti Laravel |
| GET | /api/v1/test | Public | IMPLEMENTED LOCAL; response mentah message/version |
| GET | /api/v1/health | Public | IMPLEMENTED LOCAL; envelope JSON, 200/503 |

OpenAPI mencakup 35 operasi v1 (2 implemented local, 33 DRAFT) plus satu operasi /up di luar v1; Postman memiliki 36 operasi kontrak plus 4 request pengujian arsitektur. Authentication, profile & settings, dashboard, income/tip, expense, vehicle, service reminder dan financial report masih DRAFT. Sanctum foundation telah disiapkan, tetapi penerbitan token melalui login/register belum tersedia. Database memiliki 2 tabel fondasi lokal yang dilaporkan tersedia dan 7 tabel bisnis DRAFT.

**Jangan menghapus mock data atau mock authentication FE sampai endpoint relevan telah diimplementasikan, diuji BE, diserahkan dan lulus integrasi FE.** DTO/model, repository dan UI dapat disiapkan berdasarkan contoh draft. Teks pesan umum bukan kunci logika FE.

## 3. Konfigurasi koneksi

| Lingkungan | Base URL v1 |
|---|---|
| Postman lokal pada komputer yang menjalankan BE | http://127.0.0.1:8000/api/v1 |
| Android emulator pada komputer host BE | http://10.0.2.2:8000/api/v1 |
| Production | Belum ditentukan; gunakan HTTPS setelah deploy |

Jika BE berjalan di laptop berbeda, 127.0.0.1 dan 10.0.2.2 tidak menunjuk otomatis ke komputer BE. Gunakan endpoint lokal yang memang dapat dijangkau pada jaringan terpercaya setelah BE menyediakan alamat dan akses yang sesuai, atau tunggu deployment. Jangan mengasumsikan server production sudah aktif. CORS web lokal mengikuti whitelist; Android native tidak tunduk pada CORS browser. Autentikasi/otorisasi tetap diperlukan untuk endpoint bisnis private kelak.

## 4. Kontrak utama FE/BE

- Request JSON dan response menggunakan snake_case.
- Envelope standar success/message/data; validation error menambah errors; list memakai meta pagination.
- Endpoint /test dan /up adalah pengecualian envelope. /health memakai envelope standar.
- Rancangan private authentication: Sanctum personal access token (Bearer, bukan JWT); simpan token dengan Flutter Secure Storage. Token asli baru tersedia setelah authentication diimplementasikan.
- Nominal IDR direncanakan berupa string desimal dengan dua digit, bukan floating point; gunakan representasi presisi tetap.
- Income memakai order_amount dan tip_amount terpisah; total dihitung backend.
- Expense menggunakan category_id.
- Service reminder menggunakan last_service_date dan interval_months, bukan kilometer. Jadwal dan riwayat dipisahkan; perhitungan jadwal oleh backend.
- Report menggunakan /reports?period=daily|weekly|monthly|custom sesuai rancangan; net_income = total_income - total_expense.
- Aturan domain, masa berlaku token, enum, filter dan constraint detail masih membutuhkan review bersama sebelum implementasi.

## 5. Cara memakai paket

1. Ekstrak ZIP; buka API_CONTRACT.md dan DATABASE_SCHEMA.md.
2. Buka openapi.yaml dengan validator/editor OpenAPI.
3. Import ketiga file Postman. Gunakan collection â€œRIDEON REST API v1 - Architectureâ€, environment â€œRIDEON Local - Architectureâ€ dan folder â€œ00 - Systemâ€ serta â€œ90 - Architecture Verificationâ€ ketika server lokal dapat dijangkau.
4. Jangan jalankan folder DRAFT. allow_draft_requests tetap false; production guard memblokir pengiriman selama deployment belum siap. Jangan mengisi/membagikan environment yang berisi token, password atau secret asli.
5. Gunakan contoh response DRAFT untuk mock frontend, bukan sebagai bukti endpoint tersedia. Jangan menjalankan migration atau seeder bisnis hanya karena schema ada dalam dokumen.
6. Catat jika model FE tidak sesuai dengan kontrak. Perubahan disetujui FE/BE dan diperbarui bersamaan di Markdown, OpenAPI dan Postman.

## 6. Baseline verifikasi (hasil konfirmasi BE)

| Pemeriksaan | Hasil |
|---|---|
| Laravel combined architecture regression | 32/32 PASS |
| System health check automated | 6/6 PASS |
| Health check Postman | 9/9 PASS |
| Real Postman architecture testing | 31/31 PASS |
| Documentation integrity | 26/26 PASS |
| File integrity | 6/6 PASS |
| Cross-documentation parity | PASS |
| API v1 parity | 35/35 PASS |
| OpenAPI total / Postman contract parity | 36/36 PASS |

Hasil lokal di atas dilaporkan BE; bukan uji end-to-end pada perangkat FE. OpenAPI telah diverifikasi menggunakan validator 3.0.3; Postman diuji dengan Newman terhadap fixture serta telah dilaporkan lulus di backend lokal oleh BE. JSON Schema Postman resmi tidak diverifikasi secara terpisah. Kegagalan database diuji melalui simulasi, bukan gangguan hosting nyata.

## 7. Acceptance FE

- [ ] Enam dokumen diterima dan dapat dibuka.
- [ ] Base URL environment, status implemented/draft, dan batas koneksi antar perangkat dipahami.
- [ ] Struktur JSON response, format nominal, tip dan service interval dipahami.
- [ ] FE tetap menggunakan mock untuk modul draft hingga handoff tiap fitur.
- [ ] FE memberikan tanggapan terhadap keputusan domain yang masih DRAFT.
- [ ] Tidak ada token/secret asli yang dibagikan.
- [ ] Jika koneksi lokal tidak tersedia, FE tidak menyatakan integrasi end-to-end PASS; menunggu akses BE/deployment.

Status handoff: BE READY FOR DELIVERY; FE ACKNOWLEDGEMENT PENDING. Commit dan merge repository belum dilakukan pada saat paket ini disiapkan.

## 8. SHA256 manifest enam file baseline

| File | SHA256 |
|---|---|
| `docs/API_CONTRACT.md` | `6cdec367ce49fa54427055279084e3ad0741f7e4964fc5b6c096c8394d6ddb8b` |
| `docs/DATABASE_SCHEMA.md` | `0d293c7747bc717c3fcdb577ea60b3883d241f6b395f8a64bbe87df07264d11f` |
| `docs/openapi.yaml` | `6eb8ca4844eeeb10d239b663988dc9a6d5f60e5aa3b21325cb8af1756003283d` |
| `docs/postman/RIDEON.postman_collection.json` | `268975af67fd7567e0379d54140ffc6e4ed31360436a41d50d251abcc892618a` |
| `docs/postman/RIDEON_Local.postman_environment.json` | `7a7cf23f6945f89179d7e3fc41464641cf27af4a600fb96ea208baf83a60ba2c` |
| `docs/postman/RIDEON_Production.postman_environment.json` | `6f55ab62bf415452a85e022c6a6fd0fd31777857f6484092d128f961da9cfe7b` |
