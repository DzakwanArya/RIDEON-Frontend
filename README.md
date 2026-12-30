# RIDEON — Ride Smart, Earn More

RIDEON adalah aplikasi pengelolaan keuangan berbasis mobile
yang membantu driver ojek online mencatat pendapatan,
pengeluaran, tip customer, serta mengelola jadwal
perawatan kendaraan.

## Features

- Authentication menggunakan Laravel Sanctum
- Splash Screen dan Onboarding
- Dashboard keuangan
- Income Tracker
- Customer Tip
- Expense Tracker
- Vehicle Management
- Service Reminder
- Service History
- Financial Reports
- User Profile
- Change Password
- Notification Settings
- Light Mode, Dark Mode, dan System Mode
- REST API Integration
- Secure Token Storage

## Technology Stack

### Frontend

- Flutter
- Dart
- Provider
- Dio
- GoRouter
- Flutter Secure Storage
- Shared Preferences
- FL Chart
- Material Design

### Backend

- Laravel 12
- PHP 8.3
- MySQL
- Laravel Sanctum
- REST API v1
- Railway

## Backend API

Production Base URL:

https://rideon-backend-production.up.railway.app/api/v1/

Backend Repository:

https://github.com/Sams-Yd/RIDEON-Backend

## Application Architecture

```text
Flutter UI
    ↓
Provider
    ↓
Repository
    ↓
Dio API Client
    ↓
Laravel REST API
    ↓
MySQL Database
```

## Installation

Clone repository:

```bash
git clone https://github.com/DzakwanArya/RIDEON-Frontend.git
cd RIDEON-Frontend
```

Install dependencies:

```bash
flutter pub get
```

Run application:

```bash
flutter run --dart-define=APP_ENV=production
```

## Production Build

```bash
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://rideon-backend-production.up.railway.app/api/v1/
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Security

- Bearer Token Authentication
- Secure Storage
- Token Expiration Handling
- HTTP 401 Handling
- Protected Routes
- User Data Isolation
- Environment-Based Token Storage
- HTTPS Production API

## Project Status

- Frontend implementation: Completed
- Backend deployment: Completed
- API integration implementation: Completed
- Release APK build: Successful
- End-to-end verification: Pending

Primary Vehicle, offline write synchronization,
and automated device notifications are outside
the current MVP scope.

---

RIDEON — Ride Smart, Earn More.