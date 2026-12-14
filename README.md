# GadgetKu 2010

Aplikasi katalog gadget berbasis Flutter untuk Tugas Proyek Akhir **Aplikasi Mobile (DIF61144)** & **Praktikum Aplikasi Mobile**, Departemen Informatika, Universitas Andalas.

- **Nama Proyek:** `gadgetku_2010`
- **Application ID:** `dev.appmob.ibra.gadgetku_2010`
- **Nama Aplikasi (Android):** `GadgetKu 2010`

## Fitur Utama

- **Autentikasi Firebase (`AuthService` & `AuthGate`)**  
  Registrasi, login, dan logout dengan email & password menggunakan Firebase Authentication, pesan error berbahasa Indonesia, serta pembatasan akses halaman utama sebelum login melalui `authStateChanges`.
- **Integrasi REST API (`ProductService` & `ProductProvider`)**  
  Mengambil katalog produk elektronik (`smartphones`, `laptops`, `tablets`, `mobile-accessories`) dari DummyJSON API (`https://dummyjson.com/products/category/{category}`) tanpa API key, dilengkapi model `Product.fromJson`, pemeriksaan `statusCode`, timeout 15 detik, serta penanganan state loading, data, kosong, dan error dengan tombol **Coba Lagi**.
- **Pencarian, Filter, & Pengurutan**  
  Pencarian nama/kategori produk, filter kategori dengan `ChoiceChip`, dan pengurutan (Default, Harga terendah, Harga tertinggi, Rating tertinggi).
- **Tampilan Grid/List, Gambar, & Tipografi**  
  Dukungan tampilan Grid dan List, `ProductImage` dengan `loadingBuilder` dan `errorBuilder`, aset logo lokal (`assets/images/logo_gadgetku.png`), serta font kustom `Poppins`.
- **State Management (`Provider`)**  
  Menggunakan `MultiProvider` dengan `ProductProvider`, `FavoriteProvider`, dan `SettingsProvider` (`context.watch` untuk tampilan, `context.read` untuk aksi).
- **Penyimpanan Lokal (`sqflite` & `shared_preferences`)**  
  - **SQLite (`FavoriteDatabase`):** Menyimpan daftar produk favorit per pengguna (`user_id`, `product_id`, `created_at`) di `gadgetku_2010.db` dengan operasi tambah, tampil, hapus satuan, dan hapus semua.
  - **SharedPreferences (`SettingsProvider`):** Menyimpan preferensi mode gelap (`is_dark_mode`) dan mode tampilan Grid/List (`home_is_grid_view`).
- **Animasi & Gesture**  
  `Hero` animation gambar produk dari `HomePage` ke `DetailPage`, animasi `AnimatedSwitcher` (`ScaleTransition` + `FadeTransition`) pada ikon favorit, serta gesture swipe-to-delete (`Dismissible`) di `FavoritesPage`.
- **Pengujian Otomatis (`test/`)**  
  Terdiri dari 6 unit test di `test/product_unit_test.dart` (`Product.fromJson`, `ProductService` dengan `MockClient`, `ProductProvider`) dan 3 widget test di `test/widget_test.dart` (`HomePage` & `DetailPage` dengan fake service/provider).

## Struktur Folder

```text
lib/
├── main.dart                         # Entry point, MultiProvider, ThemeData light/dark
├── firebase_options.dart             # Konfigurasi FlutterFire
├── database/
│   └── favorite_database.dart        # Helper SQLite untuk data favorit
├── models/
│   └── product.dart                  # Model Product + fromJson/toJson
├── providers/
│   ├── favorite_provider.dart        # ChangeNotifier untuk daftar favorit
│   ├── product_provider.dart         # ChangeNotifier untuk katalog, filter, dan sorting
│   └── settings_provider.dart        # ChangeNotifier untuk tema & tampilan Grid/List
├── services/
│   ├── auth_gate.dart                # StreamBuilder pemantau status autentikasi
│   ├── auth_service.dart             # Layanan register, login, logout Firebase Auth
│   └── product_service.dart          # Layanan HTTP GET ke DummyJSON API
├── pages/
│   ├── login_page.dart               # Halaman login
│   ├── register_page.dart            # Halaman registrasi akun
│   ├── home_page.dart                # Halaman utama katalog produk
│   ├── detail_page.dart              # Halaman detail produk
│   ├── favorites_page.dart           # Halaman daftar favorit
│   └── settings_page.dart            # Halaman profil, pengaturan, dan logout
└── widgets/
    └── product_image.dart            # Widget Image.network dengan loadingBuilder & errorBuilder

test/
├── product_unit_test.dart            # Unit test model, service (MockClient), dan provider
└── widget_test.dart                  # Widget test HomePage & DetailPage
```

## Menjalankan & Menguji Proyek

```bash
# Mengunduh dependensi
flutter pub get

# Menjalankan analisis statis
flutter analyze

# Menjalankan seluruh unit test dan widget test
flutter test

# Menjalankan aplikasi di perangkat/emulator
flutter run
```

## Build APK Release

Pastikan file `android/key.properties` dan keystore `.jks` sudah disiapkan secara lokal (keduanya diabaikan oleh `.gitignore` dan tidak di-commit ke repositori), lalu jalankan:

```bash
flutter build apk --release
```

Hasil build akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.
