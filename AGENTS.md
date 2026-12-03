> **ATURAN TERBARU (menang atas semua isi di bawah):** proyek ini memakai
> `provider` + `ChangeNotifier` + `Consumer`. **DILARANG** memakai
> `flutter_riverpod`/`riverpod`. **Drift TETAP dipakai** sebagai sumber data di
> balik Repository. Baca `PLAN-AFL2.md` sebelum mengerjakan apa pun.

# UpahKu — Panduan Build (Flutter, Front-End Dulu)

> Gajimu, sampai gajian.

UpahKu adalah aplikasi mobile untuk pekerja bergaji bulanan. Aplikasi menghitung **Uang Aman Harian**, mencatat pengeluaran, mengingatkan tagihan, memberi **peringatan dini** saat uang diperkirakan habis sebelum gajian, dan membantu pengguna **menghindari pinjol ilegal** (cek legalitas OJK, kalkulator biaya, panduan hak saat ditagih).

Dokumen ini ditulis agar bisa dieksekusi **bertahap di OpenCode**. Mulai dari nol, **tampilan (front-end) dulu**, database menyusul di fase berikutnya.

- Mata kuliah: Mobile Application Development (AFL-1), Universitas Ciputra Surabaya
- Penyusun: Fahrurzaky Nur Pratama (NIM 1076012514905)
- Desain UI acuan (28 layar, klik antar-layar): https://claude.ai/artifact/JvQgSdxDwjXj6ffuH614QA
- Proyek lokal: `C:\dev\upahku`

---

## 0. Cara memakai README ini di OpenCode

1. Taruh file ini di root proyek (`C:\dev\upahku\README.md`). Salin juga sebagai `AGENTS.md` supaya OpenCode selalu membacanya.
2. Kerjakan **satu fase per sesi**. Jangan minta semua sekaligus.
3. Perintah awal tiap fase (ganti nomor fase):

   ```
   Baca README.md. Kerjakan HANYA Fase 1. Ikuti "Aturan main" dan "Kriteria selesai" fase itu.
   Setelah selesai jalankan flutter analyze, perbaiki semua error, lalu berhenti dan laporkan ringkas.
   ```
4. Setelah tiap fase: `flutter analyze`, lalu `flutter run`, cek di HP, baru lanjut fase berikutnya.
5. Commit tiap fase selesai (`git commit -m "fase 1: tema dan navigasi"`), supaya mudah dibatalkan kalau salah arah.

### Aturan main untuk agen (wajib)

- Jangan menambah package di luar daftar di bagian 3 tanpa izin.
- Jangan membuat fitur di luar fase yang diminta.
- Semua teks tampilan berbahasa Indonesia, mengikuti teks di desain.
- Jangan menaruh logika bisnis di widget. Hitungan ada di `ViewModel` atau fungsi murni di `domain/`.
- Semua akses data lewat **interface Repository**. Widget tidak boleh tahu data berasal dari memori atau database.
- Tombol dan area sentuh minimal 44×44 dp. Kontras teks harus terbaca.

---

## 1. Kebutuhan sistem (requirements)

### Di komputer (Windows)

| Kebutuhan | Keterangan |
|---|---|
| Flutter SDK (stable) | Cek dengan `flutter --version` |
| Dart | Ikut Flutter |
| Android SDK + platform-tools | Untuk `adb` dan build APK |
| JDK | Ikut Android Studio, atau JDK 17 |
| Git | Untuk commit per fase |
| VS Code atau Android Studio | Hanya untuk melihat kode |
| OpenCode | Agen pengerja |

Jalankan `flutter doctor` dan pastikan Flutter, Android toolchain, dan lisensi Android sudah hijau.

> **Peringatan dari setup Anda:** lokasi Android SDK sekarang `D:\quliah qu\app_fltr` (ada **spasi**). Build masih jalan, tetapi bila nanti muncul galat NDK/Gradle, pindahkan SDK ke folder tanpa spasi (misalnya `D:\android-sdk`), lalu atur ulang dengan `flutter config --android-sdk D:\android-sdk`.

### Di HP untuk uji coba

- Android dengan **Opsi pengembang** dan **USB debugging** aktif (atau Wireless debugging di Android 11+).
- Cek koneksi: `flutter devices` harus menampilkan status `device`, bukan `unauthorized` atau `offline`.
- Jalankan: `flutter run -d <id-perangkat>`.

---

## 2. Ruang lingkup

### Fitur dan user story

| ID | Fitur | Layar utama |
|---|---|---|
| US-01 | Setup gaji, pola gajian, biaya tetap, tabungan | Setup 1, Setup 2 |
| US-02 | Uang Aman Harian di beranda | Beranda |
| US-03 | Catat pengeluaran (CRUD penuh) | Catat, Riwayat, Detail, Ubah, Hapus |
| US-04 | Peringatan dini uang habis | Peringatan |
| US-05 | Tagihan dan pengingat H-3, H-1 | Tagihan, Form tagihan, Notifikasi |
| US-06 | Cek legalitas pinjol lewat kanal resmi OJK | Cek Legalitas |
| US-07 | Kalkulator biaya pinjaman | Kalkulator |
| US-08 | Panduan hak saat ditagih | Panduan |
| US-09 | Parameter resmi (UMK, kontak OJK, tanggal pembaruan) | Pengaturan |

Tambahan yang diminta untuk tugas: **daftar, masuk, lupa kata sandi, keluar**.

### Di luar lingkup (jangan dikerjakan)

- Aplikasi **tidak memberi vonis** legal atau ilegal. Ia hanya mengarahkan ke kanal resmi OJK.
- Tidak ada fitur gaji terlambat dan tidak ada konten PHK.
- Tidak ada server atau API sendiri. Akun bersifat **lokal di perangkat**.

### Rumus inti

```
Uang Aman Harian = (gaji − biaya tetap − tabungan) ÷ jumlah hari siklus
Contoh: (5.357.982 − 2.600.000 − 535.798) ÷ 30 = Rp74.073

Perkiraan habis   = hari ini + (sisa uang ÷ rata-rata belanja 7 hari terakhir)
Peringatan tampil bila tanggal perkiraan < tanggal gajian berikutnya

Kalkulator pinjaman:
  biaya total        = total dikembalikan − pokok          (1.300.000 − 1.000.000 = 300.000)
  biaya dari pokok   = biaya ÷ pokok                       (30%)
  setara per tahun   = (biaya ÷ pokok) ÷ tenor_hari × 365  (≈ 782%)
  setara hari aman   = total dikembalikan ÷ Uang Aman Harian (≈ 17,5 hari)
```

Tulis rumus ini sebagai fungsi murni di `lib/domain/` dan **buat unit test** dengan angka contoh di atas.

---

## 3. Tech stack

| Lapisan | Pilihan | Fase |
|---|---|---|
| Bahasa dan framework | Dart, Flutter (Material 3) | 0 |
| Arsitektur | **MVVM + Repository** | 0 |
| State management | `flutter_riverpod` | 0 |
| Navigasi | `go_router` (utama) dan `MaterialPageRoute` (untuk demo tugas) | 1 |
| Form | Widget `Form`, `TextFormField`, `validator` | 2 |
| Font | `google_fonts` (Inter) | 1 |
| Format tanggal dan rupiah | `intl` | 1 |
| Grafik | `fl_chart` | 3 |
| Penyimpanan ringan (sesi, akun fase awal) | `shared_preferences` | 2 |
| Notifikasi lokal | `flutter_local_notifications` (+ `timezone`) | 4 |
| Tautan eksternal (WhatsApp, telepon, ojk.go.id) | `url_launcher` | 4 |
| **Database (fase lanjutan)** | `drift` + `drift_flutter` (SQLite), `build_runner` | 5 |
| Hash kata sandi (fase DB) | `crypto` (SHA-256 + salt) | 5 |
| Uji | `flutter_test` | tiap fase |

Pasang dengan `flutter pub add <nama>` agar versi cocok dengan SDK Anda.

### Penerapan Creational Pattern (Sesi 6)

| Pola | Dipakai di UpahKu |
|---|---|
| **Singleton** | `SessionManager` (satu sumber status masuk/keluar). Di fase DB juga `AppDatabase`. |
| **Factory Method** | `AdaptiveButton`/`AdaptiveSwitch`, memilih tampilan Material atau Cupertino sesuai platform. |
| **Abstract Factory** | `ThemeFactory`, menghasilkan satu keluarga tema (warna, tipografi, bentuk) untuk mode terang dan gelap. |
| **Builder** | `ExpenseBuilder` (nominal → kategori → catatan → tanggal → `build()`), juga `UserProfileBuilder` untuk setup. |
| **Prototype** | Tombol "Ulangi bulan depan" pada tagihan: menyalin tagihan lama dengan `clone()`/`copyWith()` lalu menggeser tanggal. |

---

## 4. Struktur folder

```
lib/
  main.dart
  app.dart                      # MaterialApp.router
  core/
    theme/                      # tokens.dart, theme_factory.dart
    router/                     # app_router.dart (go_router)
    widgets/                    # komponen bersama (tombol, kartu, field, bottom nav)
    utils/                      # format rupiah, tanggal
    session/session_manager.dart
  domain/
    models/                     # Expense, Bill, UserProfile, AppNotification
    logic/                      # safe_daily.dart, forecast.dart, loan_calc.dart
    repositories/               # antarmuka (abstract class)
  data/
    memory/                     # implementasi sementara (Fase 1-4)
    local/                      # drift: tabel + DAO + implementasi (Fase 5)
  features/
    onboarding/  auth/  setup/  home/  expenses/
    bills/  alerts/  notifications/  legal/  account/
      view/                     # layar (Widget)
      viewmodel/                # Riverpod Notifier
test/
```

Alur dependensi: `view → viewmodel → repository (interface) → data`. Arah sebaliknya dilarang.

---

## 5. Design tokens (dari desain)

| Token | Nilai |
|---|---|
| Primer (teal) | `#0E7C66`, tekan: `#0A6553`, latar lembut: `#E7F5F1` |
| Latar layar | `#F6F7F9` (kartu `#FFFFFF`) |
| Teks utama / sekunder | `#101828` / `#5B6472` |
| Garis | `#E4E7EC` (input `#D0D5DD`) |
| Bahaya | `#D92D20`, teks `#B42318`, latar `#FEF3F2` |
| Peringatan | latar `#FFF6DB`, garis `#FEDF89`, teks `#8A4B08` |
| Info / Sukses | `#175CD3` / `#067647` |
| Font | Inter (400, 500, 600, 700, 800) |
| Radius | input 14, tombol 16, kartu 18–20 |
| Ukuran layar acuan | 390×844 |
| Tinggi tombol / input | 56 / 52, area sentuh minimal 44 |
| Padding layar | 20 horizontal |

Semua nilai ini harus ada **di satu tempat** (`core/theme/tokens.dart`), tidak boleh ditulis berulang di layar.

---

## 6. Peta layar dan rute

| # | Layar | Rute `go_router` | Fase |
|---|---|---|---|
| 01 | Cover (splash) | `/splash` | 1 |
| 02–04 | Onboarding 1–3 | `/onboarding/1..3` | 1 |
| 05 | Daftar | `/daftar` | 2 |
| 06 | Masuk | `/masuk` | 2 |
| 28 | Lupa kata sandi | `/lupa` | 2 |
| 07 | Setup 1: gaji dan pola gajian | `/setup/1` | 2 |
| 08 | Setup 2: biaya tetap dan tabungan | `/setup/2` | 2 |
| 09 | Izin notifikasi | `/izin` | 4 |
| 10 | Beranda | `/beranda` (tab) | 3 |
| 11 | Beranda hari pertama (kosong) | `/beranda` (kondisi kosong) | 3 |
| 12 | Catat pengeluaran | `/catat` | 3 |
| 13 | Riwayat (cari, filter) | `/riwayat` (tab) | 3 |
| 14 | Detail catatan | `/riwayat/:id` | 3 |
| 15 | Ubah catatan | `/riwayat/:id/ubah` | 3 |
| 16 | Hapus (dialog + undo) | dialog dari Detail dan Riwayat | 3 |
| 17 | Ringkasan pengeluaran | `/ringkasan` | 3 |
| 18 | Tagihan | `/tagihan` (tab) | 4 |
| 19 | Form tagihan | `/tagihan/baru`, `/tagihan/:id` | 4 |
| 20 | Peringatan dini | `/peringatan` | 4 |
| 21 | Notifikasi | `/notifikasi` | 4 |
| 22 | Cek Legalitas | `/legalitas` | 4 |
| 23 | Kalkulator pinjaman | `/kalkulator` | 4 |
| 24 | Panduan hak saat ditagih | `/panduan` | 4 |
| 25 | Akun | `/akun` (tab) | 2 |
| 26 | Pengaturan dan parameter | `/pengaturan` | 4 |
| 27 | Keluar (bottom sheet) | modal dari Akun | 2 |

Bottom navigation (4 tab): **Beranda, Riwayat, Tagihan, Akun**. Gunakan `StatefulShellRoute` agar tiap tab menyimpan posisinya.

Redirect: belum masuk → `/masuk`. Sudah masuk tapi belum setup → `/setup/1`. Sudah setup → `/beranda`.

---

## 7. Fase pengerjaan

### Fase 0 — Fondasi proyek

**Tugas**
1. Pastikan `flutter doctor` bersih, proyek ada di `C:\dev\upahku`.
2. Pasang package fase 0–1: `flutter_riverpod`, `go_router`, `google_fonts`, `intl`.
3. Buat struktur folder bagian 4 (file kosong atau placeholder).
4. `main.dart` membungkus `ProviderScope`, `app.dart` memakai `MaterialApp.router`.

**Kriteria selesai**
- `flutter analyze` tanpa error, `flutter run` menampilkan layar placeholder di HP.

### Fase 1 — Tema, komponen, navigasi, pembuka (layar 01–04)

**Tugas**
1. `tokens.dart` dan `ThemeFactory` (Abstract Factory) dengan tema terang. Tema gelap boleh menyusul.
2. Komponen bersama: `PrimaryButton`, `SecondaryButton`, `AppCard`, `AppTextField`, `SegmentedTabs`, `BannerInfo`, `BottomNav`. Satu komponen, satu file.
3. `AdaptiveButton` dan `AdaptiveSwitch` (Factory Method).
4. Konfigurasi `go_router` lengkap dengan seluruh rute di bagian 6 (layar yang belum dibuat diisi placeholder).
5. Layar Splash, Onboarding 1–3 (ada tombol Lewati, indikator titik, Lanjut/Kembali; akhir onboarding menuju `/daftar`).
6. Satu layar memakai `Navigator.push(MaterialPageRoute(...))`, misalnya dari Onboarding 3 ke halaman "Kebijakan data" sederhana. Ini untuk demo tugas MaterialPageRoute.

**Kriteria selesai**
- Splash otomatis ke Onboarding 1, lalu bisa maju-mundur sampai Daftar.
- Tampilan sama dengan desain di HP (warna, jarak, font).

### Fase 2 — Akun lokal dan setup (layar 05–08, 25, 27, 28)

**Tugas**
1. Model `UserProfile`, `AuthRepository` (interface) dan implementasi sementara memakai `shared_preferences`.
2. `SessionManager` sebagai **Singleton**.
3. **Daftar**: nama, email, kata sandi, konfirmasi, checkbox setuju. Validasi memakai `Form` + `validator`:
   - email berformat benar (pesan: "Format email belum lengkap"),
   - kata sandi minimal 8 karakter, ada indikator kekuatan,
   - konfirmasi harus sama.
4. **Masuk**: email dan kata sandi, galat "Email atau kata sandi salah" dengan sisa percobaan (maks 3). Tombol sidik jari cukup tampilan dulu.
5. **Lupa kata sandi**: karena akun lokal, tawarkan atur ulang akun (hapus data lokal) lalu ke Daftar. Dialog konfirmasi wajib.
6. **Setup 1 dan 2** memakai `UserProfileBuilder` (Builder): gaji, pola gajian (bulanan/mingguan/dua mingguan), tanggal gajian, biaya tetap (tambah/hapus baris), tabungan 0-100% (slider kelipatan 5). Kartu rumus menampilkan Uang Aman Harian secara langsung saat input berubah.
7. **Akun** dan **Keluar** (bottom sheet konfirmasi, lalu ke `/masuk`).
8. Aktifkan aturan redirect router.

**Kriteria selesai**
- Daftar → setup → masuk ke beranda placeholder. Keluar lalu Masuk kembali berhasil. Tutup-buka aplikasi tetap masuk.
- Unit test `safe_daily.dart` lulus dengan contoh Rp74.073.

### Fase 3 — Beranda dan CRUD pengeluaran (layar 10–17)

**Tugas**
1. `Expense` model, `ExpenseRepository` (interface) dan `InMemoryExpenseRepository` berisi data contoh dari desain.
2. **Beranda**: kartu Uang Aman hari ini, banner peringatan (muncul bila forecast menandakan), aksi cepat (Catat, Cek Legalitas, Hitung pinjaman), catatan hari ini. Kondisi kosong untuk hari pertama.
3. **Create**: layar Catat dengan nominal, kategori (kotak pilihan), catatan, tanggal. Pakai `ExpenseBuilder`.
4. **Read**: Riwayat dikelompokkan per tanggal, ada cari dan filter kategori, total di atas daftar.
5. **Update**: layar Ubah dengan data terisi.
6. **Delete**: dialog konfirmasi, lalu snackbar **Urungkan**. Geser baris untuk Ubah/Hapus.
7. **Ringkasan**: `fl_chart` batang per hari dan rincian per kategori.
8. Semua form pakai `Form` + `validator` (nominal wajib dan > 0).

**Kriteria selesai**
- Tambah, lihat, ubah, hapus, dan urungkan hapus berfungsi. Uang Aman di beranda ikut berubah.
- Data hilang saat aplikasi ditutup **adalah normal** di fase ini (belum ada database).

### Fase 4 — Tagihan, peringatan, notifikasi, anti-pinjol (layar 09, 18–24, 26)

**Tugas**
1. `Bill` model, `BillRepository` + versi memori. Daftar tagihan, **Tandai lunas** (otomatis mencatat pengeluaran), FAB tambah.
2. Form tagihan: nama, nominal, jatuh tempo, pengulangan, pengingat H-3/H-1/hari-H. Tombol **Ulangi bulan depan** memakai `clone()` (Prototype).
3. **Peringatan dini**: fungsi `forecast.dart`, teks "Uang diperkirakan habis <tanggal>", grafik 7 hari dengan garis batas aman, tiga langkah saran.
4. **Notifikasi**: daftar dikelompokkan hari ini/kemarin, tandai semua dibaca. Jadwalkan notifikasi lokal untuk pengingat tagihan dan peringatan dini. Layar **Izin notifikasi** meminta izin Android 13+.
5. **Cek Legalitas**: tiga tombol kanal resmi lewat `url_launcher` (WhatsApp OJK 081-157-157-157, telepon 157, ojk.go.id). Tampilkan peringatan bahwa nama aplikasi belum tentu sama dengan nama perusahaan berizin. **Tanpa vonis dari aplikasi.**
6. **Kalkulator pinjaman** memakai `loan_calc.dart` (rumus bagian 2) dan **Panduan hak saat ditagih**.
7. **Pengaturan**: toggle notifikasi, parameter resmi (UMK acuan, kontak OJK, tanggal pembaruan; simpan sebagai konstanta/berkas JSON lokal), tombol Hapus semua data (dengan konfirmasi).

**Kriteria selesai**
- Notifikasi muncul di HP pada waktu yang dijadwalkan.
- Semua tombol di layar legalitas membuka WhatsApp, dialer, dan browser dengan benar.
- Unit test `loan_calc.dart`: 1.000.000 → 1.300.000 dalam 14 hari menghasilkan biaya 300.000, ≈782% per tahun.

### Fase 5 — Database (setelah front-end disetujui)

Tujuan: data tersimpan permanen **tanpa mengubah satu pun layar**, karena layar hanya mengenal interface Repository.

**Tugas**
1. Tambah `drift`, `drift_flutter`, `crypto`; dev: `drift_dev`, `build_runner`.
2. `AppDatabase` (Singleton) dengan tabel: `users`, `expenses`, `bills`, `notifications`, `settings`.
3. Implementasi `Drift*Repository` untuk semua interface, di `data/local/`.
4. Ganti binding provider dari `InMemory*` ke `Drift*`. Cukup di satu file provider.
5. Pindahkan akun dari `shared_preferences` ke tabel `users`. Kata sandi disimpan sebagai **hash SHA-256 + salt**, jangan teks asli.
6. Migrasi skema bernomor (`schemaVersion`), dan uji tutup-buka aplikasi.
7. Jalankan `dart run build_runner build --delete-conflicting-outputs`.

**Kriteria selesai**
- Tambah catatan, tutup paksa aplikasi, buka lagi: data masih ada.
- Tes repository memakai database in-memory Drift lulus.
- "Hapus semua data" benar-benar mengosongkan tabel.

> Catatan: Sesi 8 perkuliahan membahas MVVM dengan SQLite, jadi Fase 5 sejalan dengan materi tersebut.

### Fase 6 — Pemolesan dan serah

- Ikon aplikasi dan nama aplikasi "UpahKu".
- Tangani layar kecil (tes 360 dp) dan teks diperbesar (skala 1,3).
- Label aksesibilitas pada ikon dan tombol ikon.
- `flutter build apk --release`, uji instal di HP.
- Perbarui README dengan cara jalan dan tangkapan layar.

---

## 8. Checklist untuk tugas "Sesi 6: Flutter Widgets Assignment"

Tugas meminta penerapan widget Flutter pada aplikasi serta tiga tutorial. Pastikan semuanya terlihat saat rekaman:

- [ ] **GoRouter**: pindah layar lewat `context.go`/`context.push`, bottom nav dengan `StatefulShellRoute`, parameter rute `:id`.
- [ ] **MaterialPageRoute**: minimal satu perpindahan layar dengan `Navigator.push`.
- [ ] **Flutter Form**: Daftar, Masuk, Setup, Catat, dan Form tagihan dengan validasi.
- [ ] Widget yang beragam: `ListView`, `Card`, `TextFormField`, `Switch`, `SegmentedButton`, `Dialog`, `SnackBar`, `BottomSheet`, `Dismissible`, `Chart`.
- [ ] Creational pattern terlihat di kode (bagian 3).
- [ ] Rekaman Zoom layar penuh dan wajah, diunggah ke Google Drive dengan akses **Anyone with the link**, lalu tautannya dikumpulkan ke E-learn.

> Catatan jujur: tiga video YouTube yang Anda lampirkan tidak bisa saya buka, jadi isinya belum dipakai. Fase 1–2 sudah mencakup tiga topik tutorial berdasarkan judul di dokumen Sesi 6. Bila video memuat gaya kode khusus, sebutkan ke agen sebelum Fase 1.

---

## 9. Menjalankan dan mengatasi masalah

```powershell
cd C:\dev\upahku
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <id-perangkat>
```

| Masalah | Langkah |
|---|---|
| `flutter devices` tidak menampilkan HP | Colok ulang kabel, ganti port/kabel, pasang driver USB Samsung, terima dialog izin USB debugging di HP |
| Status `unauthorized` | Di Opsi pengembang pilih **Revoke USB debugging authorizations**, sambungkan ulang, setujui |
| ADB macet | `adb kill-server` lalu `adb start-server` |
| Tanpa kabel (Android 14) | Opsi pengembang → Wireless debugging → Pair with pairing code, lalu `adb pair IP:PORT_PAIRING` dan `adb connect IP:PORT` |
| Galat NDK/Gradle | Pindahkan Android SDK ke folder tanpa spasi |
| Setelah mengubah tabel Drift | `dart run build_runner build --delete-conflicting-outputs` |

---

## 10. Definisi selesai (seluruh proyek)

- 28 layar tampil sesuai desain dan bisa dinavigasi.
- Alur lengkap: buka aplikasi → daftar → setup → catat pengeluaran → lihat peringatan → cek legalitas → keluar → masuk lagi.
- CRUD pengeluaran dan tagihan berfungsi, data tetap setelah aplikasi ditutup (Fase 5).
- `flutter analyze` bersih dan `flutter test` lulus.
- Aplikasi tidak memberi vonis legalitas pinjol dan tidak mengirim data ke server.
