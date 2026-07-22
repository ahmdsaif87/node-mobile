# NØDE — Mobile App

Aplikasi mobile e-commerce NØDE untuk belanja produk elektronik.

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** GetX
- **Database:** sqflite_common_ffi (SQLite)
- **Backend:** Laravel REST API (Supabase PostgreSQL)

## Quick Start

```bash
cd node-mobile
flutter pub get
flutter run -d chrome          # Web
flutter run                     # Android Emulator
flutter run --dart-define=API_HOST=192.168.1.100  # HP via USB (ganti IP)
```

**Pastikan server Laravel jalan:**
```bash
cd ../node-server
php artisan serve --port=8080
```

## Features

- Katalog produk elektronik (fetch dari API)
- Search + filter by category
- Cart (SQLite persistence, survive app restart)
- Checkout dengan GPS location & reverse geocoding
- Order history & order detail
- Receipt PDF download/print
- Pull-to-refresh
- Skeleton loading
- Responsive design

## Fitur Backend

- Autentikasi token (Sanctum)
- Profile management
- Multi-address management (Home, Office, etc)
- Delivery method selection (Standard / Express)
- Payment method selection (Bank Transfer / COD)
- Shipping cost calculation

## Project Structure

```
node-mobile/
├── lib/
│   ├── app/
│   │   ├── data/models/       # Product, Order, CartItem, Address
│   │   ├── data/providers/    # API providers
│   │   ├── helpers/           # SQLite DatabaseHelper
│   │   ├── modules/           # Features (auth, home, cart, checkout, ...)
│   │   ├── routes/            # GetX route definitions
│   │   ├── services/          # API service, geocoding
│   │   ├── utils/             # Currency formatter
│   │   └── widgets/           # Skeletons, snackbar
│   └── main.dart              # App entry point
└── pubspec.yaml
```

## Run on Real Device (USB)

```bash
# 1. Aktifkan USB Debugging di HP
# 2. Colok kabel USB
# 3. Cek IP laptop: ifconfig wlo1 | grep "inet "
# 4. Run:
flutter run --dart-define=API_HOST=192.168.x.x
```

Pastikan laptop & HP satu jaringan, dan Laravel server listen di `--host=0.0.0.0`.
