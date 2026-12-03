# PLAN AFL 2 — Migrasi UpahKu ke MVVM dengan provider

> **File ini mengalahkan `AGENTS.md`/`README` lama bila ada pertentangan.**
> Desain, rumus, token warna, dan daftar layar tetap mengikuti proposal AFL 1.
> Yang berubah: state management, aturan MVVM, dan cara kerja data.

- **Tugas:** Implementing MVVM Architectural Design Pattern in Flutter (Sesi 8)
- **Dikumpulkan:** tautan repo GitHub **publik** berisi proyek Flutter + `README.md`
- **Repo:** https://github.com/zakypratama28/UpahKuLa.git (sudah publik)
- **Branch kerja:** `master`
- **Titik awal:** proyek AFL 1 di `C:\dev\upahku` yang masih memakai Riverpod + Drift.
  Pekerjaannya adalah **audit lalu migrasi**, bukan mulai dari nol.

---

## 0. Aturan wajib

`AGENTS.md` di proyek ini masih menyalin README AFL 1. Tambahkan aturan ini di
baris paling atas:

```
ATURAN TERBARU (menang atas semua isi di bawah): proyek ini memakai provider + ChangeNotifier + Consumer.
DILARANG memakai flutter_riverpod/riverpod.
Drift TETAP dipakai sebagai sumber data di balik Repository.
Baca PLAN-AFL2.md sebelum mengerjakan apa pun.
```

Aturan tambahan:

1. Jangan memindahkan atau mengganti nama folder yang sudah ada.
2. Jangan menambah package di luar daftar di bagian 3.
3. View tidak boleh memanggil Repository langsung.
4. Model, Repository, dan ViewModel tidak boleh mengimpor `package:flutter/material.dart`.
5. Semua teks tampilan berbahasa Indonesia.
6. Setelah setiap fitur dimigrasi: `flutter analyze`, perbaiki error, lalu commit.

---

## 1. Hasil analisis tugas

### Tujuan AFL 2

Membuktikan kemampuan menerapkan **MVVM** (Model–View–ViewModel) dengan
pemisahan tanggung jawab yang bersih: UI, logika bisnis, dan data.

### Syarat dosen dan wujud di UpahKu

| #   | Syarat                                                      | Wujud di UpahKu                                                        |
| --- | ----------------------------------------------------------- | ---------------------------------------------------------------------- |
| 1   | Berdasarkan proposal AFL 1                                  | US-01…US-09 dan 28 layar desain                                        |
| 2   | Proyek Flutter                                              | Repo `UpahKuLa`, dikembangkan dari AFL 1                               |
| 3   | Dependensi **`provider`**                                   | State management `provider`; Riverpod dihapus total                    |
| 4   | **Semua** entity, atribut lengkap                           | `User`, `PayProfile`, `FixedCost`, `Expense`, `Bill`, `AppNotification`, `AppParameter` |
| 5   | **Semua** Repository dengan CRUD                            | Repository per entity dengan operasi tambah/baca/ubah/hapus            |
| 6   | **Semua** ViewModel `extends ChangeNotifier`                | Tabel di bagian 4                                                      |
| 7   | View memakai **`Consumer`**                                 | Semua layar yang menampilkan data memakai `Consumer`/`Consumer2`/`Selector` |
| 8   | Semua halaman sesuai kebutuhan user                         | 28 layar, urut prioritas                                               |
| 9   | README: ringkasan MVVM, cara run, refleksi 100–200 kata     | Kerangka di bagian 8                                                   |
| 10  | Repo GitHub **publik**                                      | Bagian 9                                                               |

### Yang berubah dan yang tetap

| Hal                  | Sebelum                           | Sesudah                                                       |
| -------------------- | --------------------------------- | ------------------------------------------------------------- |
| State management     | Riverpod                          | **provider**                                                  |
| Struktur folder      | `features/*/view`, `viewmodel`    | **Dipertahankan**                                             |
| Database             | Drift (SQLite)                    | **Drift tetap**, di balik interface Repository                |
| Notifikasi terjadwal | Sudah ada                         | **Dipertahankan**; dibungkus ViewModel                        |
| Test                 | 27 file, 12 bergantung Riverpod   | Port 12 file; test domain tetap dipertahankan                 |
| Data sumber          | Drift + SharedPreferences         | **Tidak diganti**                                             |

**Catatan penting:** tugas hanya mewajibkan `provider` untuk state management.
Drift adalah pustaka penyimpanan, bukan state management. Mempertahankan Drift
di belakang Repository justru memperkuat pemisahan data dan mempertahankan
persistence yang sudah bekerja.

### Kamus migrasi Riverpod → provider

| Riverpod (lama)                   | provider (baru)                                                   |
| --------------------------------- | ----------------------------------------------------------------- |
| `ProviderScope`                   | `MultiProvider`                                                   |
| `Notifier` / `AsyncNotifier`      | `class X extends ChangeNotifier`                                  |
| `state = ...`                     | ubah field lalu `notifyListeners()`                               |
| `Provider<Repo>`                  | `Provider<Repo>` (nama sama, paketnya `provider`)                 |
| `ConsumerWidget` / `ref.watch(p)` | `StatelessWidget` + `Consumer<X>`                                 |
| `ref.read(p.notifier).metode()`   | `context.read<X>().metode()`                                      |
| `ref.watch(p.select(...))`        | `Selector<X, T>` atau `Consumer`                                  |
| `ref` di redirect `go_router`     | `refreshListenable: Listenable.merge([auth, profile])`            |
| `FutureProvider`/`AsyncValue`     | `isLoading` + `errorMessage` + `items` di ViewModel               |

---

## 2. Aturan MVVM yang harus tampak di kode

```
View (Widget) ──Consumer──► ViewModel (ChangeNotifier) ──► Repository (interface) ──► Sumber data
        ◄── notifyListeners() ──┘                              (Drift / SharedPreferences)
```

1. **Model:** kelas data murni (field `final`, `copyWith`, `toMap/fromMap` bila perlu).
   Tanpa import `flutter/material.dart`.
2. **Repository:** `abstract interface class` + implementasi. Operasi data:
   `getAll`, `getById`, `add`, `update`, `delete` sesuai kebutuhan entity.
   Repository yang sudah memakai stream boleh mempertahankan `watch*`.
3. **ViewModel:** `extends ChangeNotifier`. Memegang state (`items`, `isLoading`,
   `errorMessage`), metode CRUD, dan logika (Uang Aman, forecast). Memanggil
   `notifyListeners()` setiap state berubah. Tanpa `BuildContext` dan tanpa impor widget.
4. **View:** hanya menampilkan state dan meneruskan aksi. Pakai `Consumer<XViewModel>`.
   Dilarang memanggil Repository langsung atau menaruh rumus di widget.
5. **Injeksi:** `MultiProvider` di `main.dart` — `Provider<Repository>` lalu
   `ChangeNotifierProvider<ViewModel>`.

Selama migrasi, `ProviderScope` lama boleh tetap membungkus app untuk layar yang
belum dipindah. Setelah semua layar memakai provider, `ProviderScope` dan
Riverpod dihapus.

---

## 3. Tech stack

| Lapisan              | Pilihan                                      |
| -------------------- | -------------------------------------------- |
| Bahasa/framework     | Dart, Flutter (Material 3)                   |
| State management     | **`provider`**                               |
| Navigasi             | `go_router` (+ satu demo `MaterialPageRoute`)|
| Database             | **Drift + drift_flutter** (tetap)            |
| Preferensi ringan    | `shared_preferences`                         |
| Notifikasi lokal     | `flutter_local_notifications` + `timezone`   |
| Tautan eksternal     | `url_launcher`                               |
| Format               | `intl`                                       |
| Grafik               | `fl_chart`                                   |
| Test                 | `flutter_test`, `mocktail`                   |

---

## 4. Entity, Repository, dan ViewModel

### Entity dan Repository

| Entity            | Atribut                                                                 | Repository              |
| ----------------- | ----------------------------------------------------------------------- | ----------------------- |
| `User`            | id, name, email, passwordHash, salt, createdAt                          | `AuthRepository`        |
| `PayProfile`      | salary, payday, secondPayday, pattern, savingsPercent                   | `SettingsRepository`    |
| `FixedCost`       | id, name, type, amount                                                   | `SettingsRepository`    |
| `Expense`         | id, date, amount, category, note, createdAt                              | `ExpenseRepository`     |
| `Bill`            | id, name, amount, dueDate, monthlyRecurring, paid, paidDate, reminderDays | `BillRepository`     |
| `AppNotification` | id, title, body, type, createdAt, isRead                                 | `NotificationRepository`|
| `AppParameter`    | umkRef, ojkPhone, ojkWhatsApp, ojkSite, updatedAt                        | `ParameterRepository`   |

Catatan: `User` dan `PayProfile` sengaja tetap terpisah. Penggabungan menjadi
`UserProfile` tidak diperlukan dan berisiko mengubah alur auth/setup.

### ViewModel

| ViewModel                | Tanggung jawab                                                    | Layar                                      |
| ------------------------ | ----------------------------------------------------------------- | ------------------------------------------ |
| `AuthViewModel`          | daftar, masuk, keluar, reset akun                                 | Daftar, Masuk, Lupa, Akun, Keluar, router  |
| `ProfileViewModel`       | simpan/ubah profil, biaya tetap, tabungan, reset data             | Setup 1–2, Akun                            |
| `SetupViewModel`         | state form setup dan pratinjau Uang Aman                          | Setup 1–2                                  |
| `HomeViewModel`          | Uang Aman hari ini, sisa, forecast                                | Beranda, Beranda kosong, Peringatan        |
| `ExpenseViewModel`       | daftar, cari, filter, total, hapus + undo                         | Riwayat, Detail, Hapus, Ringkasan          |
| `AddExpenseViewModel`    | form catat/ubah pengeluaran                                       | Catat, Ubah                                |
| `BillViewModel`          | CRUD tagihan, tandai lunas (membuat Expense), ulangi bulan depan  | Tagihan, Form tagihan                      |
| `NotificationViewModel`  | daftar notifikasi, tandai dibaca                                  | Notifikasi                                 |
| `SettingsViewModel`      | toggle notifikasi, parameter resmi, hapus data                    | Pengaturan, Izin notifikasi                |
| `LoanCalcViewModel`      | biaya pinjaman, persen setahun, setara hari aman                  | Kalkulator                                 |

`AlertViewModel` tidak dibuat terpisah; perhitungan peringatan sudah ditangani
`HomeViewModel` dan fungsi murni di `domain/calculators/`.

### Prioritas layar

| Tingkat       | Layar                                                                  |
| ------------- | ---------------------------------------------------------------------- |
| **WAJIB**     | Splash, Daftar, Masuk, Setup 1–2, Beranda, Catat, Riwayat, Detail, Ubah, Hapus, Akun, Keluar |
| **SEBAIKNYA** | Tagihan, Form tagihan, Peringatan, Notifikasi, Pengaturan, Ringkasan   |
| **TAMBAHAN**  | Onboarding 1–3, Izin notifikasi, Beranda kosong, Lupa sandi, Cek Legalitas, Kalkulator, Panduan |

### Pola Creational dari Sesi 6

`SessionManager` (Singleton), `UserProfileBuilder`/`ExpenseBuilder` (Builder),
`Bill.copyWith` untuk ulangi bulan depan (Prototype), `ThemeFactory` (Abstract Factory).

---

## 5. Langkah kerja

### A0 — Audit dan dokumen

1. Update `AGENTS.md` dengan aturan provider/ChangeNotifier/Consumer.
2. Pindahkan README AFL 1 ke `docs/BUILD-GUIDE.md`.
3. Pastikan repo publik dan branch kerja `master`.
4. Audit cepat: `grep` Riverpod, daftar ViewModel/Repository/entity.
5. Commit: `docs: revisi plan AFL2 (provider, Drift tetap)`.

### M1 — Provider, Auth, Profile, Setup

1. `flutter pub add provider`. Riverpod **masih dipertahankan sementara** agar
   layar yang belum dimigrasi tetap compile.
2. Buat `lib/app/app_providers.dart` berisi `MultiProvider`:
   - `SharedPreferences`, `AppDatabase`, repository, `NotificationService`,
     `DateTime Function()`.
   - `ChangeNotifierProvider` untuk `AuthViewModel` dan `ProfileViewModel`.
3. `main.dart`: inisialisasi prefs + DB, buat repository/ViewModel, muat user,
   buat router sekali, bungkus app dengan `MultiProvider`.
4. `app/app.dart`: `UpahKuApp` menjadi `StatelessWidget`, menerima `GoRouter`.
5. `app/router.dart`: `createRouter({required AuthViewModel auth, required ProfileViewModel profile})`,
   `refreshListenable: Listenable.merge([auth, profile])`, redirect memakai
   `auth.user`, `profile.onboardingDone`, `profile.setupComplete`.
6. Migrasi ke `ChangeNotifier`: `AuthController` → `AuthViewModel` (sudah
   `ChangeNotifier`), `ProfileViewModel`, `SetupViewModel`.
7. Migrasi layar: Splash, Cover, Onboarding, Daftar, Masuk, Lupa, Setup 1–2,
   Akun, Izin notifikasi.
8. Pindahkan panggilan repository dari `splash_view`, `onboarding_view`,
   `forgot_password_view`, dan layar setup ke ViewModel.
9. `flutter analyze`; commit `feat: M1 provider auth profile setup`.

### M2 — Expense dan Beranda

1. `ExpenseViewModel` (`ChangeNotifier`): daftar, cari, filter, total,
   hapus + undo; berlangganan `watchAllExpenses()` lalu `notifyListeners()`.
2. `AddExpenseViewModel` → `ChangeNotifier`.
3. `HomeViewModel` → `ChangeNotifier`; hitung Uang Aman dan forecast dari
   repository + fungsi murni.
4. Migrasi layar Beranda, Catat, Riwayat, Detail, Ubah, Ringkasan, Peringatan.
5. `flutter analyze`; commit.

### M3 — Tagihan, Notifikasi, Pengaturan, Kalkulator

1. `BillViewModel`: CRUD, `markPaid` (membuat Expense), ulangi bulan depan.
2. `NotificationViewModel`: daftar + tandai dibaca.
3. `SettingsViewModel`: toggle, parameter OJK/UMK, hapus data.
4. `LoanCalcViewModel`: pindahkan dari `LoanFormViewModel`.
5. Tambah `AppNotification` + `NotificationRepository` dan `AppParameter` +
   `ParameterRepository` (in-memory atau Drift, pilih yang paling sedikit risiko).
6. Migrasi layar Tagihan, Form tagihan, Notifikasi, Pengaturan, Kalkulator,
   Legalitas, Panduan.
7. `flutter analyze`; commit.

### M4 — Sisa layar

1. Pastikan semua layar memakai `Consumer` dan ViewModel.
2. Hapus pemakaian `ref` yang tersisa di layar.
3. `flutter analyze`; commit.

### M5 — Hapus Riverpod dan audit MVVM

1. `flutter pub remove flutter_riverpod`; hapus `ProviderScope`, `ConsumerWidget`,
   `ref.watch`, `ref.read`, dan `data/providers.dart` lama.
2. Periksa:
   - `grep -ri riverpod lib pubspec.yaml test` → kosong.
   - Tidak ada View yang mengimpor/memanggil Repository.
   - `domain/`, `data/repositories/`, `features/*/viewmodel/` tidak mengimpor
     `package:flutter/material.dart`.
   - Semua ViewModel `extends ChangeNotifier` dan memanggil `notifyListeners()`.
   - Semua layar data memakai `Consumer`/`Consumer2`/`Selector`.
3. `flutter analyze`; commit.

### M6 — Perbaikan test

1. Test domain/format (tidak memakai Riverpod) tetap dipertahankan.
2. Port 12 file test yang memakai `ProviderScope`/`ProviderContainer`:
   - Buat `test/support/pump_app.dart` berbasis `MultiProvider`.
   - Test ViewModel langsung membuat ViewModel + fake repository.
   - Widget test memakai fake repository yang sama.
3. `flutter test` harus lulus.
4. Commit.

### M7 — README dan pengumpulan

1. Perbaiki `README-AFL2.md` agar sesuai struktur nyata (lihat bagian 8).
2. Jadikan `README.md`; README AFL 1 tetap di `docs/BUILD-GUIDE.md`.
3. Isi refleksi 100–200 kata.
4. `flutter analyze` + `flutter test` terakhir.
5. Push ke `master`; cek repo di jendela incognito.

---

## 6. Daftar periksa sebelum mengumpulkan

- [ ] `pubspec.yaml` memuat `provider`; **tidak** memuat Riverpod.
- [ ] Drift tetap ada dan dipakai di balik interface Repository.
- [ ] Pemisahan Model, Repository, ViewModel, View jelas dari struktur folder.
- [ ] Semua entity berisi atribut yang dibutuhkan.
- [ ] Repository punya operasi CRUD yang relevan.
- [ ] Setiap ViewModel `extends ChangeNotifier` dan memanggil `notifyListeners()`.
- [ ] `grep -ri riverpod lib pubspec.yaml test` kosong.
- [ ] Tidak ada View yang memakai Repository langsung.
- [ ] `grep -rl "package:flutter/material" lib/domain lib/data/repositories lib/features/*/viewmodel` kosong.
- [ ] Setiap layar data memakai `Consumer`.
- [ ] Alur utama jalan: daftar → setup → catat → ubah → hapus → keluar → masuk.
- [ ] `flutter analyze` bersih dan `flutter test` lulus.
- [ ] README baru lengkap, refleksi **100–200 kata**.
- [ ] Repo **publik**, tidak ada file rahasia.
- [ ] Tautan dibuka dari jendela samaran dan berhasil.
- [ ] Tautan dikirim di E-learn.

---

## 7. Risiko

| Risiko                                      | Antisipasi                                                              |
| ------------------------------------------- | ----------------------------------------------------------------------- |
| Agent kembali memakai Riverpod              | Aturan `AGENTS.md` + blok pembuka tiap sesi                             |
| Test lama tidak bisa dikompilasi            | Migrasi bertahap; port test di M6 sebelum `flutter test` diklaim lulus  |
| Redirect router memakai state basi          | `Listenable.merge([auth, profile])`; update flag di ViewModel           |
| View masih memanggil Repository             | Audit grep di M5; pindahkan ke ViewModel                                |
| Drift dihapus tanpa perlu                   | Drift dipertahankan; hanya state management yang bermigrasi             |
| Layar belum selesai                         | Selesaikan WAJIB + SEBAIKNYA lebih dulu, lalu TAMBAHAN                  |
| Galat NDK/Gradle karena path SDK berspasi   | Pindahkan SDK ke `D:\android-sdk` bila muncul                           |

---

## 8. Kerangka README untuk dikumpulkan

Ganti `README.md` dengan versi yang sudah diperbaiki. README AFL 1 ada di
`docs/BUILD-GUIDE.md`.

```markdown
# UpahKu — Gajimu, sampai gajian

Aplikasi mobile Flutter untuk menghitung Uang Aman Harian, mencatat pengeluaran,
mengingatkan tagihan, memberi peringatan dini, dan membantu menghindari pinjol
ilegal lewat kanal resmi OJK.

Tugas AFL 2 (Sesi 8) Mobile Application Development — Universitas Ciputra Surabaya.
Penyusun: Fahrurzaky Nur Pratama (NIM 1076012514905)
Dikembangkan dari proposal AFL 1 (panduan build awal ada di docs/BUILD-GUIDE.md).

## 1. Ringkasan pola MVVM

- Model: kelas data murni di lib/domain/models.
- Repository: antarmuka di data/repositories, implementasi Drift/SharedPreferences.
- ViewModel: ChangeNotifier di features/*/viewmodel.
- View: Widget + Consumer.

## 2. Fitur dan layar (US-01…US-09)

## 3. Struktur proyek

lib/
  main.dart          # MultiProvider
  app/               # app.dart, router.dart, app_shell.dart, theme/
  core/              # format, params, session, widgets, date
  domain/            # models, builders, calculators
  data/              # db/, repositories/, notifications/
  features/<fitur>/  # view/, viewmodel/

## 4. Cara menjalankan

flutter pub get
flutter run

## 5. Teknologi

Flutter, provider, go_router, Drift (SQLite), shared_preferences, fl_chart,
intl, url_launcher, flutter_local_notifications.

## 6. Refleksi (100–200 kata)
```

---

## 9. GitHub

Repo `https://github.com/zakypratama28/UpahKuLa.git` sudah publik. Sebelum
mengumpulkan:

1. Pastikan hasil akhir ada di branch `master`.
2. `git status` bersih dan `.gitignore` Flutter tetap ada.
3. Jangan commit `local.properties`, `key.properties`, `.env`, atau file rahasia.
4. Buka repo di jendela incognito: `lib/`, `pubspec.yaml`, dan `README.md` harus terlihat.
5. Kirim tautan di E-learn.
