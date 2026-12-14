# Ujian Praktikum Pemrograman Mobile

## Identitas Mahasiswa
* **Nama Lengkap:** Muhammad Chairul Sholeh
* **NIM:** 20230801103
* **Kategori NIM:** Ganjil
* **Kelas:** KHI001
* **Paket Soal:** Paket 2 — Personal Expense Tracker

---

## Ketentuan NIM Ganjil yang Diterapkan
* **Format Judul AppBar:** Diawali NIM (`20230801103 - Personal Expense Tracker`)
* **Layout Utama:** `ListView` (1 kolom memanjang ke bawah)
* **Tema Utama:** Hijau / Teal (`Colors.teal`) dengan fitur toggle Light Mode & Dark Mode
* **Bahasa Default:** Bahasa Inggris (`en`) dengan opsi ganti ke Bahasa Indonesia (`id`)
* **Data Input POST:** Mencantumkan NIM pada field deskripsi/catatan (`note` / `body`)

---

## Fitur Utama Aplikasi
1. **Navigasi 5 Halaman Inti:**
   * Halaman 1: Splash / Onboarding
   * Halaman 2: Beranda Daftar Pengeluaran & Ringkasan Total Otomatis (`ListView`)
   * Halaman 3: Tambah Pengeluaran Baru (Form Validasi + Pencatatan Lokasi LBS)
   * Halaman 4: Detail Pengeluaran (Nominal, Catatan NIM, & Koordinat Latitude/Longitude)
   * Halaman 5: Laporan Pengeluaran & Pengaturan Bahasa (EN/ID)
2. **Integrasi REST API (`http`):** Mengambil data awal (`GET`), menambahkan data (`POST`), dan menghapus data (`DELETE`) dari endpoint JSONPlaceholder dengan konversi nominal simulasi (`id * 10000`).
3. **Penyimpanan Lokal JSON (`path_provider`):** Menyimpan dan memuat daftar transaksi secara persisten ke file `expenses.json`.
4. **Location-Based Service (`geolocator`):** Mengambil koordinat GPS perangkat saat mencatat transaksi pengeluaran.
5. **Lokalisasi (`flutter_localizations` / `intl`):** Mendukung peralihan bahasa Inggris (`en`) dan Indonesia (`id`) secara dinamis.

---

## Dokumentasi Screenshot Aplikasi

> **Catatan:** Simpan gambar screenshot ke dalam folder `screenshots/` di repositori ini agar tampil otomatis di GitHub.

### 1. Halaman Splash / Onboarding
![Splash Screen](screenshots/01_splash.png)

### 2. Halaman Utama (`ListView` — Light Mode & Dark Mode)
| Light Mode | Dark Mode |
| :---: | :---: |
| ![Home Light](screenshots/02_home_light.png) | ![Home Dark](screenshots/03_home_dark.png) |

### 3. Halaman Tambah Pengeluaran & Ambil Lokasi (LBS)
![Add Expense](screenshots/04_add_expense.png)

### 4. Halaman Detail Pengeluaran
![Detail Expense](screenshots/05_detail_expense.png)

### 5. Halaman Laporan & Pengaturan Bahasa (EN / ID)
![Report & Settings](screenshots/06_report_settings.png)

---

## Bukti Pengujian (`flutter test`)

Seluruh 3 skenario pengujian (**Unit Test Model `Expense.fromJson`**, **Unit Test Perhitungan Total**, dan **Widget Test Antarmuka**) telah dijalankan dan dinyatakan lolos (`All tests passed!`):

![Hasil Flutter Test](screenshots/07_flutter_test.png)

---

## Rilis Aplikasi (APK)
File instalasi Android (`app-release.apk`) hasil perintah `flutter build apk --release` tersedia pada:
* Folder [`release/app-release.apk`](release/app-release.apk) atau menu **Releases** di repositori GitHub ini.
