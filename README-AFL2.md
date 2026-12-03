# UpahKu — Gajimu, sampai gajian

Aplikasi mobile Flutter untuk pekerja bergaji bulanan. UpahKu menghitung **Uang Aman Harian**, mencatat pengeluaran, mengingatkan tagihan, memberi **peringatan dini** saat uang diperkirakan habis sebelum gajian, dan membantu menghindari **pinjol ilegal** (cek legalitas lewat kanal resmi OJK, kalkulator biaya pinjaman, panduan hak saat ditagih).

Tugas **AFL 2 (Sesi 8): Implementing MVVM Architectural Design Pattern in Flutter**
Mata kuliah Mobile Application Development, Universitas Ciputra Surabaya.
Penyusun: Fahrurzaky Nur Pratama (NIM 1076012514905)

Aplikasi ini dikembangkan dari proposal AFL 1 (konsep, user story, dan desain 28 layar). Panduan build awal ada di [`docs/BUILD-GUIDE.md`](docs/BUILD-GUIDE.md).

---

## 1. Ringkasan pola MVVM

MVVM (Model–View–ViewModel) memisahkan antarmuka, logika, dan data ke tiga lapisan yang masing-masing punya satu tanggung jawab.

```
 View (Widget)  ──Consumer──►  ViewModel (ChangeNotifier)  ──►  Repository  ──►  Sumber data
      ▲                              │                                         (memori / SQLite)
      └────── notifyListeners() ◄────┘
```

| Komponen       | Tanggung jawab                                                                                                                                                                               | Di UpahKu                                                                                                                                                                      |
| -------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Model**      | Data dan aturan bisnis. Kelas murni tanpa ketergantungan ke UI.                                                                                                                              | `UserProfile`, `FixedCost`, `Expense`, `Bill`, `AppNotification`, `AppParameter`                                                                                               |
| **Repository** | Satu pintu akses data: tambah, baca, ubah, hapus (CRUD). View dan ViewModel tidak tahu data berasal dari mana.                                                                               | `AuthRepository`, `ProfileRepository`, `ExpenseRepository`, `BillRepository`, `NotificationRepository`, `ParameterRepository`                                                  |
| **ViewModel**  | Menyimpan state layar (daftar, `isLoading`, `errorMessage`), menjalankan logika (hitung Uang Aman, perkiraan habis), memanggil Repository, lalu memberi tahu View lewat `notifyListeners()`. | `AuthViewModel`, `ProfileViewModel`, `ExpenseViewModel`, `HomeViewModel`, `AlertViewModel`, `BillViewModel`, `NotificationViewModel`, `LoanCalcViewModel`, `SettingsViewModel` |
| **View**       | Menampilkan state dan meneruskan aksi pengguna ke ViewModel. Memakai `Consumer` dari paket `provider`. Tidak berisi logika bisnis.                                                           | Seluruh layar di folder `views` / `features/*/view`                                                                                                                            |

**Aturan yang dijaga di kode**

- View tidak memanggil Repository langsung; semua lewat ViewModel.
- Model, Repository, dan ViewModel tidak mengimpor `package:flutter/material.dart`.
- Semua ViewModel `extends ChangeNotifier` dan memanggil `notifyListeners()` saat state berubah.
- Rumus (Uang Aman, perkiraan habis, biaya pinjaman) berupa fungsi murni di `domain/logic`, sehingga mudah diuji.
- Dependensi disuntikkan lewat `MultiProvider` di `main.dart`.

**Mengapa MVVM untuk UpahKu:** hitungan uang dan peringatan dini adalah logika yang harus benar, jadi perlu terpisah dari tampilan agar mudah diuji dan dirawat. Pemisahan Repository juga memungkinkan data dipindah dari memori ke SQLite tanpa mengubah satu layar pun.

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

Tambahan: splash, onboarding, daftar, masuk, lupa kata sandi, akun, keluar. Akun bersifat lokal di perangkat (tanpa server).

Aplikasi **tidak memberi vonis** legal atau ilegal; ia mengarahkan pengguna ke kanal resmi OJK.

Rumus inti: `Uang Aman Harian = (gaji − biaya tetap − tabungan) ÷ jumlah hari siklus`. Contoh: (5.357.982 − 2.600.000 − 535.798) ÷ 30 = Rp74.073.

---

## 3. Struktur proyek

<!-- SESUAIKAN dengan folder lib/ yang sebenarnya sebelum dikumpulkan -->

```
lib/
  main.dart                  # MultiProvider: Repository + ViewModel
  app.dart                   # MaterialApp.router
  core/                      # tema, router (go_router), widget bersama, session
  domain/
    models/                  # MODEL (entity)
    logic/                   # fungsi murni: safe_daily, forecast, loan_calc
    repositories/            # antarmuka REPOSITORY
  data/
    memory/                  # implementasi Repository (data di memori)
  features/
    <fitur>/
      view/                  # VIEW (Consumer)
      viewmodel/             # VIEWMODEL (ChangeNotifier)
```

| Entity (Model)             | Repository                            | ViewModel                                | View utama                            |
| -------------------------- | ------------------------------------- | ---------------------------------------- | ------------------------------------- |
| `UserProfile`, `FixedCost` | `AuthRepository`, `ProfileRepository` | `AuthViewModel`, `ProfileViewModel`      | Daftar, Masuk, Setup, Akun            |
| `Expense`                  | `ExpenseRepository`                   | `ExpenseViewModel`, `HomeViewModel`      | Beranda, Catat, Riwayat, Detail, Ubah |
| `Bill`                     | `BillRepository`                      | `BillViewModel`, `AlertViewModel`        | Tagihan, Form tagihan, Peringatan     |
| `AppNotification`          | `NotificationRepository`              | `NotificationViewModel`                  | Notifikasi                            |
| `AppParameter`             | `ParameterRepository`                 | `SettingsViewModel`, `LoanCalcViewModel` | Pengaturan, Legalitas, Kalkulator     |

---

## 4. Cara menjalankan

**Prasyarat:** Flutter SDK (stable), Android SDK atau emulator, atau HP Android dengan USB debugging aktif.

```bash
git clone https://github.com/zakypratama28/UpahKuLa.git
cd UpahKuLa
flutter pub get
flutter devices                 # pastikan perangkat berstatus "device"
flutter run                     # atau: flutter run -d <id-perangkat>
```

**Alur uji cepat**

1. Buka aplikasi, lewati onboarding, **Daftar** akun baru.
2. Isi **Setup** gaji, biaya tetap, dan tabungan, lalu lihat Uang Aman di **Beranda**.
3. **Catat** pengeluaran, lihat di **Riwayat**, **Ubah**, lalu **Hapus** (coba **Urungkan**).
4. Buka **Peringatan**, **Tagihan**, **Cek Legalitas**, dan **Kalkulator**.
5. **Keluar**, lalu **Masuk** kembali.

---

## 5. Teknologi

Flutter (Dart), `provider` (state management MVVM), `go_router` (navigasi), `fl_chart` (grafik), `intl` (format rupiah dan tanggal), `url_launcher` (kanal resmi OJK).

---

## 6. Refleksi

<!--
TULIS SENDIRI, 100–200 KATA, lalu hapus komentar ini.
Pertanyaan pemandu (jawab dengan pengalaman nyata Anda):
- Apa yang berubah saat logika dipindah dari widget ke ViewModel?
- Apa bedanya Notifier/ref.watch (Riverpod) dengan ChangeNotifier/Consumer (provider) saat Anda memigrasikannya?
- Apa gunanya Repository bagi aplikasi ini?
- Kesulitan apa yang benar-benar Anda alami, dan bagaimana mengatasinya?
-->

(isi di sini)
