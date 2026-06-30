# ABI VAPOR - Aplikasi Pencatatan Toko Vape

ABI VAPOR adalah aplikasi Android yang dibuat untuk membantu operasional toko vape sehari-hari, terutama dalam mencatat transaksi penjualan dan pengeluaran dengan lebih rapi, cepat, dan mudah dipantau. Dengan aplikasi ini, aktivitas kas harian tidak lagi bergantung pada catatan manual, sehingga pemilik atau tim toko bisa melihat pergerakan uang dengan lebih jelas.

Aplikasi ini dibangun menggunakan Flutter dan terhubung dengan Firebase Authentication untuk proses login, serta Cloud Firestore untuk menyimpan data pengguna dan transaksi secara real-time. Selain pencatatan transaksi, ABI VAPOR juga menyediakan ringkasan harian, riwayat transaksi, dan grafik sederhana yang membantu membaca kondisi operasional toko dari waktu ke waktu.

## Fitur Utama

- Login dan sign up user toko.
- Profil user berisi username, nama vaporista, dan cabang.
- Dashboard transaksi hari ini.
- Ringkasan penjualan, pengeluaran, dan saldo harian.
- Riwayat transaksi dengan grouping per tanggal.
- Grafik tren transaksi 7 hari dan 30 hari.
- Tambah, edit, dan hapus transaksi.

## Platform

Repository ini saat ini difokuskan untuk **Android**.

- Folder platform aktif hanya `android/`.
- Konfigurasi Firebase aktif juga hanya untuk Android.
- Build release sudah mendukung keystore sendiri untuk signing production.

## Teknologi

- Flutter
- Firebase Core
- Firebase Auth
- Cloud Firestore
- intl
- fl_chart

## Struktur Data Inti

Collection Firestore yang dipakai saat ini:

```text
users
transactions
```

Field user yang dipakai:

```text
username
vaporistaName
branch
createdAt
```

Field transaksi yang dipakai:

```text
description
amount
type
category
timestamp
```

Nilai `type`:

```text
PENJUALAN
PENGELUARAN
```

## Setup Project

1. Install dependency:

```bash
flutter pub get
```

2. Pastikan file Firebase Android tersedia:

```text
android/app/google-services.json
lib/firebase_options.dart
```

3. Jalankan aplikasi:

```bash
flutter run
```

## Build Release Android

Project ini sudah mendukung release signing dengan keystore sendiri.

File yang relevan:

- `android/app/key.properties`
- `android/app/upload-keystore.jks`
- `android/app/build.gradle.kts`

Build APK release:

```bash
flutter build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Struktur Penting

- `lib/main.dart`: entry point, setup locale Indonesia, inisialisasi Firebase, dan auth gate.
- `lib/services/auth_service.dart`: login, sign up, sign out.
- `lib/screens/login_screen.dart`: halaman login.
- `lib/screens/signup_screen.dart`: halaman pendaftaran user.
- `lib/screens/home_screen.dart`: shell navigasi utama.
- `lib/screens/today_page.dart`: dashboard dan transaksi hari ini.
- `lib/screens/history_page.dart`: histori dan grafik transaksi.
- `lib/screens/profile_screen.dart`: profil user aktif.
- `lib/widgets/transaction_form.dart`: form tambah/edit transaksi.
- `lib/widgets/daily_summary_card.dart`: kartu histori transaksi per hari.

## Catatan Implementasi

- Username login diubah menjadi email internal dengan format `username@abivapestore.app`.
- Locale utama aplikasi adalah `id_ID`.
- `flutter analyze` sudah bersih pada kondisi repo saat ini.
- Test bawaan di `test/widget_test.dart` masih belum merepresentasikan perilaku aplikasi saat ini.
