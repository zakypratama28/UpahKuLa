# UpahKu — Gajimu, sampai gajian

Aplikasi mobile Flutter untuk pekerja bergaji bulanan. UpahKu menghitung
**Uang Aman Harian**, mencatat pengeluaran, mengingatkan tagihan, memberi
peringatan dini saat uang diperkirakan habis sebelum gajian, dan membantu
menghindari pinjol ilegal lewat kanal resmi OJK.

Tugas **AFL 2 (Sesi 8): Implementing MVVM Architectural Design Pattern in Flutter**
dan **AFL 3: Flutter Unit & Widget Testing**
Mata kuliah Mobile Application Development — Universitas Ciputra Surabaya.
Penyusun: Fahrurzaky Nur Pratama (NIM 1076012514905)

Aplikasi ini dikembangkan dari proposal AFL 1. Panduan build awal ada di
[`docs/BUILD-GUIDE.md`](docs/BUILD-GUIDE.md).

---

## 1. Ringkasan pola MVVM

MVVM memisahkan antarmuka, logika, dan data ke tiga lapisan yang masing-masing
punya satu tanggung jawab.

```
 View (Widget)  ──Consumer──►  ViewModel (ChangeNotifier)  ──►  Repository  ──►  Sumber data
      ▲                              │                                         (Drift / prefs / memori)
      └────── notifyListeners() ◄────┘
```

| Komponen       | Tanggung jawab                                                                 | Di UpahKu                                                                 |
| -------------- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------------- |
| **Model**      | Data murni tanpa ketergantungan ke UI.                                         | `User`, `PayProfile`, `FixedCost`, `Expense`, `Bill`, `AppNotification`, `AppParameter` |
| **Repository** | Satu pintu akses data: tambah, baca, ubah, hapus.                               | `AuthRepository`, `SettingsRepository`, `ExpenseRepository`, `BillRepository`, `NotificationRepository`, `ParameterRepository` |
| **ViewModel**  | Menyimpan state layar, menjalankan logika, memanggil Repository, lalu `notifyListeners()`. | `AuthViewModel`, `ProfileViewModel`, `SetupViewModel`, `HomeViewModel`, `ExpenseViewModel`, `AddExpenseViewModel`, `BillViewModel`, `NotificationViewModel`, `SettingsViewModel`, `LoanCalcViewModel` |
| **View**       | Menampilkan state dan meneruskan aksi. Memakai `Consumer` dari `provider`.      | Seluruh layar di `features/*/view`                                        |

**Aturan yang dijaga di kode**

- View tidak memanggil Repository langsung; semua lewat ViewModel.
- Model, Repository, dan ViewModel tidak mengimpor `package:flutter/material.dart`.
- Semua ViewModel `extends ChangeNotifier` dan memanggil `notifyListeners()`.
- Rumus Uang Aman, forecast, dan biaya pinjaman berupa fungsi murni di
  `domain/calculators/`.
- Dependensi disuntikkan lewat `MultiProvider` di `main.dart` dan
  `app/app_providers.dart`.

**Mengapa MVVM untuk UpahKu:** hitungan uang dan peringatan dini harus benar.
Memisahkan logika dari tampilan membuat rumus mudah diuji, sementara Repository
membuat sumber data bisa diganti tanpa menyentuh layar.

---

## 2. Fitur

| ID    | Fitur                                            | Layar                               |
| ----- | ------------------------------------------------ | ----------------------------------- |
| US-01 | Setup gaji, pola gajian, biaya tetap, tabungan   | Setup 1, Setup 2                    |
| US-02 | Uang Aman Harian                                 | Beranda                             |
| US-03 | Catat pengeluaran (Create, Read, Update, Delete) | Catat, Riwayat, Detail, Ubah, Hapus |
| US-04 | Peringatan dini uang habis                       | Peringatan                          |
| US-05 | Tagihan dan pengingat                            | Tagihan, Form tagihan, Notifikasi   |
| US-06 | Cek legalitas pinjol lewat kanal resmi OJK       | Cek Legalitas                       |
| US-07 | Kalkulator biaya pinjaman                        | Kalkulator                          |
| US-08 | Panduan hak saat ditagih                         | Panduan                             |
| US-09 | Parameter resmi (UMK, kontak OJK)                | Pengaturan                          |

Tambahan: splash, onboarding, daftar, masuk, lupa kata sandi, akun, keluar.
Akun dan data tersimpan lokal di perangkat, tanpa server.

Aplikasi **tidak memberi vonis** legal atau ilegal; ia mengarahkan pengguna ke
kanal resmi OJK.

Rumus inti:
`Uang Aman Harian = (gaji − biaya tetap − tabungan) ÷ jumlah hari siklus`.
Contoh: (5.357.982 − 2.600.000 − 535.798) ÷ 30 = Rp74.073.

---

## 3. Struktur proyek

```
lib/
  main.dart                  # MultiProvider + inisialisasi repository
  app/
    app.dart                 # MaterialApp.router
    router.dart              # go_router + redirect sesi
    app_providers.dart       # daftar Provider/ChangeNotifierProvider
    app_shell.dart           # bottom navigation
    theme/                   # token, warna, teks, tema
  core/
    date/  format/  params/  session/  widgets/
  domain/
    models/                  # MODEL
    builders/                # Builder
    calculators/             # fungsi murni: Uang Aman, forecast, biaya pinjaman
  data/
    db/                      # Drift: tabel + AppDatabase
    repositories/            # antarmuka + implementasi
    notifications/           # penjadwal notifikasi lokal
  features/
    <fitur>/
      view/                  # VIEW (Consumer)
      viewmodel/             # VIEWMODEL (ChangeNotifier)
```

| Entity                        | Repository                                   | ViewModel                              | View utama                              |
| ----------------------------- | -------------------------------------------- | -------------------------------------- | --------------------------------------- |
| `User`                        | `AuthRepository`                             | `AuthViewModel`                        | Daftar, Masuk, Lupa, Akun               |
| `PayProfile`, `FixedCost`     | `SettingsRepository`                         | `ProfileViewModel`, `SetupViewModel`   | Setup 1–2, Akun                         |
| `Expense`                     | `ExpenseRepository`                          | `ExpenseViewModel`, `AddExpenseViewModel`, `HomeViewModel` | Beranda, Catat, Riwayat, Detail, Ubah, Ringkasan |
| `Bill`                        | `BillRepository`                             | `BillViewModel`                        | Tagihan, Form tagihan                   |
| `AppNotification`             | `NotificationRepository`                     | `NotificationViewModel`                | Notifikasi                              |
| `AppParameter`                | `ParameterRepository`                        | `SettingsViewModel`                    | Pengaturan, Legalitas                   |

Data utama (pengguna, pengeluaran, tagihan, biaya tetap) disimpan di **Drift
(SQLite)**. Preferensi disimpan di `shared_preferences`. Notifikasi dan parameter
resmi memakai repository in-memory agar mudah diganti tanpa mengubah layar.
Data keuangan dipisahkan per akun (`userId`): akun baru mulai dari setup kosong,
sedangkan akun lama tetap menyimpan datanya masing-masing.

---

## 4. Cara menjalankan

**Prasyarat:** Flutter SDK (stable), Android SDK/emulator, atau HP Android dengan
USB debugging aktif.

```bash
git clone https://github.com/zakypratama28/UpahKuLa.git
cd UpahKuLa
flutter pub get
flutter devices
flutter run
```

**Alur uji cepat**

1. Buka aplikasi, baca onboarding, lalu **Daftar** akun baru.
2. Isi **Setup** gaji, biaya tetap, dan tabungan; lihat Uang Aman di **Beranda**.
3. **Catat** pengeluaran, lihat di **Riwayat**, lalu **Ubah** dan **Hapus**.
4. Buka **Tagihan**, tandai lunas, lalu cek **Notifikasi**.
5. Buka **Peringatan**, **Cek Legalitas**, dan **Kalkulator**.
6. **Keluar**, lalu **Masuk** kembali.

**Menjalankan test**

```bash
flutter analyze
flutter test
```

---

## 5. Pengujian (AFL 3 — Unit & Widget Testing)

Fokus pengujian AFL 3 ada pada dua fitur:

| Fitur | Logika yang diuji | Jenis | File test |
| --- | --- | --- | --- |
| Daftar akun | Validasi form (nama, email, sandi minimal 8 karakter, konfirmasi sandi, centang persetujuan), indikator kekuatan sandi, serta alur `AuthViewModel.register` (berhasil masuk sesi dan gagal menampilkan pesan) | Unit + widget | `test/features/auth/viewmodel/auth_viewmodel_test.dart`, `test/features/auth/view/register_view_test.dart` |
| Uang Aman Harian | Rumus `(gaji − biaya tetap − tabungan) ÷ jumlah hari siklus` (contoh Rp74.073), sisa uang aman hari ini, batas belanja, input negatif, dan pratinjau langsung di layar Setup | Unit + widget | `test/domain/calculators/safe_daily_amount_test.dart`, `test/features/setup/view/setup_view_test.dart` |

Setiap test mengikuti pola **Arrange–Act–Assert** yang ditandai komentar di
dalam kode. Test memakai `flutter_test` (sudah ada di `dev_dependencies`) dan
fake repository di `test/support/` sehingga tidak membutuhkan database atau
perangkat.

```bash
flutter analyze
flutter test
flutter test test/domain/calculators/safe_daily_amount_test.dart
flutter test test/features/auth/view/register_view_test.dart
```

Hasil: 107 test lulus (71 unit test dan 36 widget test). Cakupan baris untuk
logika yang diuji: `safe_daily_amount.dart` 100%, `budget_plan.dart` 100%,
`pay_cycle.dart` 95%, dan `register_view.dart` 98%.

---

## 6. Teknologi

Flutter (Dart), `provider` (state management MVVM), `go_router` (navigasi),
`drift` + `drift_flutter` (SQLite), `shared_preferences`, `fl_chart`,
`intl`, `url_launcher`, `flutter_local_notifications`, dan `timezone`.

---

## 7. Refleksi

Sebelum tugas ini, saya menganggap MVVM hanya soal memindahkan kode dari widget
ke kelas lain. Saat memigrasikan UpahKu dari Riverpod ke provider, saya baru
merasakan bedanya: View benar-benar hanya membaca state lewat `Consumer`,
sementara `ChangeNotifier` memegang alur data. Bagian tersulit adalah memutus
ketergantungan View pada Repository, terutama di layar tagihan dan riwayat yang
sebelumnya menghitung dan menyimpan data sendiri. Saya memindahkan operasi itu
ke ViewModel, lalu memastikan setiap perubahan memanggil `notifyListeners()`.
Menghubungkan beberapa ViewModel lewat `MultiProvider` dan menjaga router tetap
mengikuti status login juga butuh beberapa percobaan. Repository membuat Drift
bisa dipakai tanpa mengubah layar. Saya juga belajar bahwa migrasi besar lebih
aman dilakukan per fitur, dengan `flutter analyze` dan test setiap tahap.
Hasilnya, kode lebih mudah dibaca, dirawat, dan diuji.
