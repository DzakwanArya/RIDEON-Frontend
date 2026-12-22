
# 🏍️ RIDEON — Frontend

### Ride Smart, Earn More.

![Status](https://img.shields.io/badge/Status-In%20Development-orange)
![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.13.4-0175C2?logo=dart)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-purple)
![Tests](https://img.shields.io/badge/Tests-30%20Passed-brightgreen)
![Platform](https://img.shields.io/badge/Platform-Android-green)

## 📖 About RIDEON

RIDEON merupakan aplikasi mobile yang dirancang untuk membantu
driver ojek online dalam mengelola pendapatan, tip customer,
pengeluaran, perawatan kendaraan, dan laporan keuangan secara
terstruktur dan efisien.

Project ini menggunakan Flutter sebagai frontend dan Laravel REST
API sebagai backend yang dikembangkan secara terpisah.

## ✨ Planned Features

- Authentication (Login dan Register)
- Interactive Dashboard
- Income Tracker
- Customer Tip Tracker
- Expense Tracker
- Vehicle Management
- Service Reminder
- Service History
- Financial Reports
- Daily, Weekly, and Monthly Reports
- Profile Management
- Notification Settings
- Light Mode dan Dark Mode

Service Reminder menggunakan tanggal servis terakhir dan interval
bulan untuk menentukan jadwal servis berikutnya.

## 🛠️ Tech Stack

### Frontend

| Technology | Purpose |
| --- | --- |
| Flutter | Mobile Application Framework |
| Dart | Programming Language |
| Provider | State Management |
| Dio | HTTP Client |
| GoRouter | Routing and Navigation |
| Material Design 3 | UI Framework |
| Flutter Secure Storage | Secure Token Storage |
| Shared Preferences | Local Preferences |
| Google Fonts | Typography |
| Lucide Icons Flutter | Icon Library |
| Flutter SVG | SVG Assets |
| FL Chart | Financial Visualization |
| Intl | Currency and Date Formatting |
| Connectivity Plus | Network Connectivity Status |

### Backend

| Technology | Purpose |
| --- | --- |
| Laravel 12 | REST API Framework |
| Laravel Sanctum | Bearer Token Authentication |
| MySQL | Database |
| Railway | Planned Backend Deployment |

## 🏗️ Architecture

RIDEON menggunakan Feature-Based Architecture dengan pendekatan
MVVM (Model-View-ViewModel) dan Provider sebagai state management.

```mermaid
flowchart TD
    A[Presentation Layer] --> B[Provider / ViewModel]
    B --> C[Repository]
    C --> D[API Service]
    D --> E[Dio HTTP Client]
    E --> F[Laravel REST API]
    F --> G[(MySQL Database)]
```

Diagram tersebut menggambarkan target arsitektur aplikasi.
Repository dan API Service untuk setiap fitur akan dikembangkan
pada tahap Core Features Development.

## 📁 Project Structure

```text
RIDEON-Frontend/
├── android/
├── assets/
│   ├── animations/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── config/
├── docs/
│   └── api/
│       └── API_CONTRACT.md
├── lib/
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── network/
│   │   ├── routes/
│   │   ├── storage/
│   │   ├── theme/
│   │   └── utils/
│   ├── features/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── expense/
│   │   ├── income/
│   │   ├── onboarding/
│   │   ├── profile/
│   │   ├── reports/
│   │   ├── service_reminder/
│   │   ├── settings/
│   │   ├── splash/
│   │   └── vehicle/
│   ├── shared/
│   │   ├── extensions/
│   │   ├── models/
│   │   └── widgets/
│   ├── app.dart
│   └── main.dart
├── test/
├── .gitignore
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## ⚙️ Getting Started

### Prerequisites

Pastikan perangkat sudah memiliki:

- Flutter SDK 3.47.5
- Dart SDK 3.13.4 atau versi kompatibel
- Android Studio
- Android SDK
- Android Emulator atau perangkat Android
- Visual Studio Code
- Git

### Clone Repository

```bash
git clone https://github.com/DzakwanArya/RIDEON-Frontend.git
cd RIDEON-Frontend
git switch develop
```

### Install Dependencies

```bash
flutter pub get
```

### Environment Configuration

Salin template konfigurasi development menggunakan PowerShell:

```powershell
Copy-Item config/development.example.json config/development.json
```

Contoh konfigurasi Android Emulator:

```json
{
  "APP_ENV": "development",
  "API_BASE_URL": "http://10.0.2.2:8000/api/v1/"
}
```

Alamat 10.0.2.2 mengarah ke komputer host Android Emulator.
Jika backend berjalan pada komputer lain, gunakan alamat server
yang dapat diakses oleh emulator.

### Run Application

```bash
flutter devices
flutter run --dart-define-from-file=config/development.json
```

## 🌐 API Configuration

RIDEON menggunakan REST API dengan versioning v1.

| Environment | Base URL |
| --- | --- |
| Development | http://10.0.2.2:8000/api/v1/ |
| Staging | To Be Announced |
| Production | To Be Announced |

### Planned API Modules

- Authentication
- Profile
- Dashboard
- Income
- Expense
- Vehicle
- Service Reminder
- Financial Report
- Notification Settings

Dokumentasi API tersedia pada:

[API Contract v1 Draft](docs/api/API_CONTRACT.md)

> API Contract masih berstatus draft dan menunggu persetujuan
> final frontend dan backend. Endpoint bisnis belum dikonfirmasi
> tersedia. Frontend menggunakan mock data selama pengembangan
> UI sebelum tahap integrasi API.

## 🔐 Security

- Bearer Token Authentication menggunakan Laravel Sanctum.
- Secure Storage untuk penyimpanan token.
- Auth Interceptor untuk konfigurasi Authorization Header.
- HTTPS wajib untuk staging dan production.
- Environment configuration lokal tidak disimpan di Git.
- Token, password, dan credential tidak boleh dimasukkan
  ke dalam repository.

## 🧪 Testing

### Static Analysis

```bash
flutter analyze
```

### Automated Testing

```bash
flutter test
```

### Latest Test Results

| Test Category | Passed |
| --- | --- |
| Widget and Theme Provider | 3/3 |
| API Exception | 6/6 |
| Routing and Navigation | 4/4 |
| Environment Configuration | 10/10 |
| API Endpoint Constants | 7/7 |
| Total | 30/30 |

Static Analysis: No issues found.

Pengujian saat ini mencakup fondasi frontend dan belum mencakup
integrasi langsung dengan server backend.

## 🌿 Git Workflow

| Branch | Purpose |
| --- | --- |
| main | Stable Release |
| develop | Development Integration |
| feature/* | Feature Development |
| fix/* | Bug Fix |

Alur pengembangan:

```mermaid
flowchart LR
    A[feature branch] -->|Pull Request| B[develop]
    B -->|Release Pull Request| C[main]
```

### Conventional Commits

| Prefix | Description |
| --- | --- |
| feat | New Feature |
| fix | Bug Fix |
| docs | Documentation |
| style | Code Formatting |
| refactor | Code Refactoring |
| test | Testing |
| chore | Maintenance |
| perf | Performance Improvement |

## 🗺️ Development Roadmap

### Phase 1 — Project Foundation

- [x] Development Environment Setup
- [x] Project Initialization and GitHub
- [x] Folder Structure and Architecture
- [x] Dependencies Installation
- [x] Provider Configuration
- [x] Dio HTTP Client
- [x] Routing and Navigation
- [x] Environment Configuration
- [x] API Contract Draft Alignment
- [x] Final Automated Testing
- [ ] Pull Request and Merge

### Phase 2 — UI/UX Foundation

- [ ] Design System
- [ ] Splash Screen
- [ ] Onboarding
- [ ] Authentication UI

### Phase 3 — Core Features Development

- [ ] Main Navigation
- [ ] Dashboard
- [ ] Income and Tip Tracker
- [ ] Expense Tracker
- [ ] Vehicle Management
- [ ] Service Reminder
- [ ] Financial Reports
- [ ] Profile and Settings
- [ ] UI/UX Polish

### Phase 4 — Backend API Integration

- [ ] Final API Contract Agreement
- [ ] Authentication Integration
- [ ] Business API Integration
- [ ] Integration Testing

### Phase 5 — Testing, Optimization and Release

- [ ] Application Testing
- [ ] Performance Optimization
- [ ] Android Build and Release
- [ ] Documentation and Presentation

## 👨‍💻 Development Team

### Frontend Developer

- GitHub: [DzakwanArya](https://github.com/DzakwanArya)

### Backend Developer

- Laravel REST API Development

## 📌 Project Status

Currently under development.

---

<p align="center">
  <strong>🏍️ RIDEON</strong><br>
  Ride Smart, Earn More.
</p>
