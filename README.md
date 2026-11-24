# UpahKu: Gajimu, sampai gajian

Aplikasi mobile Flutter untuk pekerja bergaji UMK di Batam. Aplikasi menghitung **Uang Aman Harian**, mencatat pengeluaran dalam tiga ketukan, dan mengarahkan pengguna ke kanal resmi OJK untuk **cek legalitas pinjol** sebelum meminjam.

README ini disusun dari dokumen `Mobile_App_Proposal_Upahku_Fahrurzaky.docx` dan materi Sesi 6 (Creational Pattern). Urutannya dari nol: alat, tampilan (front-end) dulu, lalu logika, database, dan fitur lanjutan. Dokumen proposal adalah sumber kebenaran; kalau README ini bertentangan dengan proposal, ikuti proposal.

---

## 0. Catatan penting sebelum mulai

1. **Akun bersifat lokal.** Revisi desain menambahkan Cover, Daftar, Masuk, Lupa kata sandi, dan Akun/Logout, tetapi tidak memakai server maupun cadangan cloud. Akun dan data keuangan hanya tersimpan di perangkat. Alur baru: Splash, Cover, Daftar/Masuk, Onboarding, Setup, Beranda.
2. **Video YouTube tidak ikut dipakai.** Tiga tautan video tidak bisa saya buka, jadi README ini tidak mengikuti isinya. Kalau ada langkah di video yang ingin diikuti, sebutkan topiknya dan saya sesuaikan.
3. **Versi paket tidak saya kunci.** Pakai `flutter pub add <paket>` supaya yang terpasang versi terbaru yang kompatibel, dan baca dokumentasi paketnya saat ada perintah yang berbeda dari yang tertulis di sini.
4. **Angka UMK, JKP, dan kontak OJK** harus diverifikasi ke sumber resmi sebelum rilis (lihat Bagian 7 proposal). Nilai di README ini hanya nilai bawaan.
5. **Jadwal kuliah** (cek ulang di E-Learning): AFL 2 (implementasi MVVM) 2 Desember 2026, AFL 3 (unit testing) 16 Desember 2026.

---

## 1. Tool dan requirement

### 1.2 Perangkat lunak

| Tool                                               | Untuk apa                                      | Wajib?          |
| -------------------------------------------------- | ---------------------------------------------- | --------------- |
| Ekstensi **Dart** dan **Flutter** (di Antigravity) | Highlight, debug, hot reload                   | Ya              |
| **Flutter SDK** (channel stable)                   | Framework dan Dart                             | Ya              |
| **Android Studio**                                 | Android SDK, emulator, lisensi                 | Ya              |
| **Git** dan akun **GitHub**                        | Versi kode                                     | Ya              |
| **Node.js LTS**                                    | Menginstal skill agen (`npx`) dan Firebase CLI | Ya untuk Fase 6 |
| **Figma**                                          | Prototipe untuk presentasi                     | Disarankan      |
| **Firebase** (paket Spark, gratis)                 | Remote Config dan Crashlytics                  | Mulai Fase 6    |

Flutter punya jadwal rilis stabil sepanjang 2026 (3.41, 3.44, 3.47, dan 3.50 yang dijadwalkan November). Jangan mengunci angka versi; pasang stable terbaru lalu jalankan `flutter --version` dan catat hasilnya di proposal.

### 1.3 Kemampuan yang dipakai

Dasar Dart dan widget Flutter, state management Riverpod, SQL dasar lewat Drift, notifikasi lokal, dan unit test untuk kalkulator.

### 1.4 Biaya

Pengembangan gratis. Publikasi ke Google Play butuh akun pengembang berbayar sekali bayar. iOS butuh Mac dan akun tahunan, jadi rilis awal fokus ke **Android**.

---

## 2. Instalasi dari nol

### 2.1 Flutter dan Android

1. Ikuti panduan resmi di <https://docs.flutter.dev/install> untuk sistem operasimu.
2. Pasang Android Studio, buka sekali, lalu lewat **SDK Manager** pasang Android SDK, _Command-line Tools_, dan _Emulator_.
3. Terima lisensi dan cek semuanya:

```bash
flutter doctor --android-licenses
flutter doctor -v
```

Semua centang hijau untuk Flutter dan Android toolchain sebelum lanjut. Chrome atau Visual Studio boleh kosong karena target kita Android.

### 2.2 Antigravity

1. Unduh dari <https://antigravity.google/download> lalu buka. Saat pertama dibuka kamu akan memilih cara memakainya dan diminta masuk.
2. Buka menu **Extensions**, cari `Dart`, lalu pasang ekstensi **Dart** dan **Flutter**.
3. Hubungkan agen ke Dart dan Flutter MCP server supaya agen bisa membaca error analyzer dan pohon widget:
   - Buka panel Agent (`Ctrl/Cmd + L`), buka menu opsi (`...`), pilih **MCP Store**, cari `Dart`, klik **Install**. Atau buat file `.agents/mcp_config.json` di root proyek:

```json
{
  "mcpServers": {
    "dart": { "command": "dart", "args": ["mcp-server"] }
  }
}
```

4. Pasang skill resmi Dart dan Flutter ke proyek (butuh Node.js), dijalankan di root proyek setelah Fase 1:

```bash
npx skills add flutter/agent-plugins --skill '*' --agent universal --yes
npx skills add dart-lang/skills --skill '*' --agent universal --yes
```

5. Uji: di panel Agent ketik "Jalankan analyzer pada proyek ini dan ringkas hasilnya". Kalau agen bisa menjawab dengan hasil `dart analyze`, integrasi berfungsi.

Jika perintah atau menu berbeda di versimu, ikuti <https://docs.flutter.dev/ai/antigravity>.

### 2.3 Cara bekerja dengan agen

- Berikan **satu tugas kecil per prompt** (satu layar atau satu kalkulator), lalu jalankan aplikasi dan baca kodenya sebelum lanjut.
- Selalu sertakan nama file, layar, dan user story. Contoh prompt ada di tiap fase di bawah.
- Simpan aturan proyek (stack, struktur folder, larangan) di `AGENTS.md` di root. Isinya ada di Bagian 9.
- Commit ke Git setiap fase selesai. Jangan biarkan agen mengubah banyak hal tanpa commit di antaranya.

---

## 3. Ruang lingkup

### 3.1 Rilis 1 (MVP): empat story Must + alur akun lokal

| Story | Isi                                    |
| ----- | -------------------------------------- |
| US-01 | Setup siklus gajian                    |
| US-02 | Anggaran otomatis dan Uang Aman Harian |
| US-03 | Pencatat cepat (tiga ketukan, offline) |
| US-06 | Cek Legalitas lewat kanal resmi OJK    |

Revisi desain menambahkan akun lokal (Cover, Daftar, Masuk, Lupa kata sandi, Akun/Logout), Riwayat/Ubah/Hapus, Tagihan, Peringatan dini, Notifikasi, Cek Legalitas lengkap, dan Kalkulator Biaya Pinjaman. Semua tetap offline dan tanpa server.

### 3.2 Rilis lanjutan

| Fitur                     | Status                             |
| ------------------------- | ---------------------------------- |
| Peringatan dini           | Diimplementasikan                  |
| Pengingat tagihan         | Diimplementasikan (daftar tagihan) |
| Kalkulator biaya pinjaman | Diimplementasikan                  |
| Remote Config             | Belum                              |
| Panduan hak saat ditagih  | Belum                              |
| Ekspor ringkasan PDF      | Belum                              |

### 3.3 Tidak dibuat

Koneksi ke bank atau e-wallet, pengajuan atau penyaluran pinjaman, basis data legalitas pinjol buatan sendiri, server, cadangan cloud, forum, chatbot AI, dan fitur investasi. Akun bersifat lokal di perangkat.

---

## 4. Desain UI

Gaya: minimalis, profesional, dan hangat. Satu warna aksen (hijau teal) untuk aksi utama, banyak ruang kosong, angka besar untuk informasi terpenting, dan target sentuh minimal 44 px.

### 4.1 Token desain

| Token                       | Nilai                 | Dipakai untuk                          |
| --------------------------- | --------------------- | -------------------------------------- |
| `primary`                   | `#0E7C66`             | Tombol utama, hero Beranda, item aktif |
| `primarySoft`               | `#E3F3EF`             | Kartu pratinjau, ikon latar            |
| `primaryBorder`             | `#CFE9E2`             | Garis kartu pratinjau                  |
| `background`                | `#F6F7F9`             | Latar layar                            |
| `surface`                   | `#FFFFFF`             | Kartu, input                           |
| `border`                    | `#E4E7EC` / `#D0D5DD` | Garis kartu / garis input              |
| `text`                      | `#0F172A`             | Teks utama                             |
| `textMuted`                 | `#5B6472`             | Teks sekunder                          |
| `textFaint`                 | `#667085`             | Label navigasi                         |
| `warningBg` / `warningText` | `#FFF4D6` / `#8A4B08` | Peringatan dan grafik belanja          |
| `danger`                    | `#B42318`             | Galat validasi dan aksi hapus          |

Semua pasangan teks-latar di atas memenuhi kontras 4.5:1. Jangan menandai status hanya dengan warna; tambahkan ikon atau teks.

| Aspek          | Nilai                                                                                 |
| -------------- | ------------------------------------------------------------------------------------- |
| Font           | **Inter** (400, 500, 600, 700), dibundel di `assets/fonts/` agar tetap tampil offline |
| Judul layar    | 24 px, tebal                                                                          |
| Angka hero     | 42-48 px, tebal                                                                       |
| Label          | 13-14 px, 600                                                                         |
| Spasi          | kelipatan 4 dan 8 px; margin layar 20 px                                              |
| Radius         | tombol 16, input 12, kartu 16, hero 24                                                |
| Tombol utama   | tinggi 54, penuh lebar                                                                |
| Navigasi bawah | Beranda, Riwayat, **+ Catat** di tengah, Tagihan, Akun                                |
| Ikon           | Material Icons rounded atau outline, tanpa emoji                                      |

### 4.2 Komponen yang dibuat sekali lalu dipakai ulang

`PrimaryButton`, `SecondaryButton`, `AppCard`, `LabeledTextField`/`LabeledMoneyField`, `MoneyInput` (format Rupiah sambil mengetik), `CategoryMark`, `AppSegmentedTabs`, `InfoBanner` (hijau dan kuning), `AppPageHeader`, `StepRow`, dan `AppBottomNav`.

---

## 5. Peta layar dan rute

```text
/splash ──► /cover ──► /onboarding ──► /register ──► /setup ──► /home
             │           (lewati)                          │
             └─ /login ──► /forgot-password ────────────────┘

/home (shell)
  ├─ /home (Beranda)
  ├─ /home/add               (Catat pengeluaran)
  ├─ /history                (Riwayat)
  │     └─ /history/edit/:id (Ubah/Hapus catatan)
  ├─ /bills                  (Tagihan)
  ├─ /profile                (Akun)
  ├─ /legality               (Cek Legalitas)
  ├─ /warning                (Peringatan dini)
  ├─ /notifications          (Notifikasi)
  ├─ /calculator             (Kalkulator Biaya Pinjaman)
  └─ /settings               (Pengaturan)
```

Aturan pengalihan (`redirect` di `go_router`):

- Belum login: rute selain `/splash`, `/cover`, `/login`, `/register`, `/forgot-password`, dan `/onboarding` diarahkan ke `/cover`.
- Setup belum selesai: rute lain diarahkan ke `/onboarding` atau `/setup`.
- Setup sudah selesai: `/onboarding`, `/setup`, `/cover`, `/login`, `/register`, dan `/forgot-password` diarahkan ke `/home`.
- Onboarding hanya tampil sekali (disimpan di SharedPreferences).
- Akun dan data keuangan disimpan lokal; tidak ada server atau cadangan cloud.

---

## 6. Spesifikasi layar

Semua teks antarmuka berbahasa Indonesia. Nominal selalu Rupiah dengan pemisah ribuan (`Rp74.073`). Contoh angka di bawah memakai contoh hitungan Bagian 3.4 proposal.

### 6.1 Splash (`/splash`)

- Latar `primary` penuh, logo U putih di kotak rounded, teks **UpahKu**, tagline **Gajimu, sampai gajian.**, dan catatan kecil "Data tersimpan di perangkatmu. Tanpa akun."
- Perilaku: tampil sekitar 1,2 detik sambil memuat pengaturan, lalu menuju `/onboarding` (pertama kali), `/setup` (onboarding selesai, setup belum), atau `/home`.
- Jangan menahan pengguna lebih lama dari yang diperlukan untuk memuat data.

### 6.2 Onboarding (`/onboarding`, 3 layar)

Satu `PageView`, tombol **Lanjut**, tautan **Lewati**, dan penunjuk titik. Tidak ada login.

| Layar | Judul                       | Isi                                              |
| ----- | --------------------------- | ------------------------------------------------ |
| 1     | Tahu batas belanja hari ini | Kartu contoh Uang Aman Harian                    |
| 2     | Catat dalam tiga ketukan    | Contoh nominal, kategori, simpan                 |
| 3     | Cek pinjol sebelum meminjam | Ikon perisai dan tulisan "lewat kanal resmi OJK" |

Layar 3 punya tombol **Mulai** yang menuju `/setup`.

### 6.3 Setup (`/setup`) , US-01

Bidang:

| Bidang                         | Tipe                     | Validasi                                                                              |
| ------------------------------ | ------------------------ | ------------------------------------------------------------------------------------- |
| Gaji bersih per bulan          | Rupiah                   | Wajib, lebih dari 0                                                                   |
| Tanggal gajian tiap bulan      | 1-31                     | Wajib; tanggal 29-31 dipakai sebagai "hari terakhir bulan" jika bulannya lebih pendek |
| Kos, Kiriman keluarga, Cicilan | Rupiah                   | Opsional, boleh diisi nanti                                                           |
| Tabungan                       | Pilihan 0%, 5%, 10%, 20% | Bawaan 10%                                                                            |

- Kartu **Uang Aman Harian** di bawah form berubah langsung saat input diubah.
- Tombol **Mulai pakai** aktif setelah gaji dan tanggal gajian valid. Pesan galat harus jelas ("Gaji harus lebih dari 0").
- Biaya tetap berupa daftar kartu: ketuk untuk mengubah nama/nominal, hapus, atau tambah biaya lain.
- Targetnya selesai di bawah dua menit.
- Pola gajian dua kali sebulan dan mingguan belum tersedia; kontrolnya ditandai agar tidak memberi angka yang menyesatkan.

### 6.4 Beranda (`/home`) , US-02

Dari atas ke bawah:

1. Header tanggal panjang, sapaan "Halo, ...", dan ikon notifikasi dengan badge.
2. **Hero** hijau: "Uang Aman Hari Ini" berisi batas harian, bilah pemakaian, "Terpakai", "Sisa", "Menuju gajian", dan "Sisa bulan ini".
3. Kartu peringatan bila uang diperkirakan habis sebelum gajian.
4. Tiga aksi cepat: Catat, Cek Legalitas, dan Hitung pinjaman.
5. Daftar "Catatan hari ini" berisi pengeluaran terbaru, dengan tautan **Lihat semua**.
6. Navigasi bawah: Beranda, Riwayat, **+ Catat**, Tagihan, dan Akun.

Sisa uang aman yang tidak terpakai terbawa ke hari berikutnya. Angka di hero harus berubah seketika setiap ada catatan baru.

### 6.5 Catat pengeluaran (`/home/add`) , US-03

- Alur berlabel **1 · Nominal**, **2 · Kategori**, **3 · Simpan**.
- Input nominal berupa kolom angka standar dengan pemisah ribuan dan keyboard numerik otomatis.
- Kategori bawaan: makan, transport, kebutuhan harian, pulsa dan data, kirim keluarga, hiburan, lainnya.
- Catatan dan tanggal dipilih berdampingan; tanggal tidak boleh melewati hari ini.
- Status di bawah nominal menunjukkan apakah masih di bawah batas harian.
- Berfungsi tanpa internet. Catatan bisa diedit dan dihapus dari Riwayat lewat geser kiri.

### 6.6 Cek Legalitas (`/legality`) , US-06

Layar ini **tidak memakai API**. Isinya teks panduan dan tombol.

- Kartu peringatan kuning: nama aplikasi belum tentu sama dengan nama perusahaan berizin; cocokkan perusahaan, aplikasi, dan domain.
- Tiga kartu kanal: **Buka WhatsApp OJK** (081-157-157-157), **Telepon Kontak OJK 157**, **Buka direktori di ojk.go.id**.
- Panduan empat langkah: buka chat, ketik "Menu", pilih "Cek Legalitas", ketik nama perusahaan atau aplikasi.
- Teks kaki: aplikasi tidak menentukan legal atau ilegal, keputusan ada pada OJK, dan tanggal terakhir panduan diperbarui.
- Nomor, alamat, dan tanggal pembaruan disimpan sebagai **parameter** dengan nilai bawaan tertanam di kode (nantinya dikelola lewat Remote Config).

### 6.7 Layar tambahan setelah revisi desain

| Layar             | Rute                | Isi utama                                                      |
| ----------------- | ------------------- | -------------------------------------------------------------- |
| Cover             | `/cover`            | Kenalan produk, tombol Mulai, tautan Masuk                     |
| Daftar            | `/register`         | Nama, email, kata sandi, konfirmasi, persetujuan privasi       |
| Masuk             | `/login`            | Email, kata sandi, pesan galat, tautan lupa sandi              |
| Lupa kata sandi   | `/forgot-password`  | Penjelasan lokal, reset sandi perangkat, konfirmasi            |
| Riwayat           | `/history`          | Tab minggu/hari/bulan, total, geser untuk ubah dan hapus       |
| Ubah/Hapus        | `/history/edit/:id` | Nominal, kategori, catatan, tanggal, konfirmasi hapus          |
| Tagihan           | `/bills`            | Bulan berjalan, tab belum lunas/lunas, tambah, tandai lunas    |
| Peringatan dini   | `/warning`          | Grafik 7 hari, estimasi uang habis, tiga saran, Cek Legalitas  |
| Notifikasi        | `/notifications`    | Pengingat tagihan, kelompok hari ini/kemarin, tandai dibaca    |
| Akun              | `/profile`          | Info akun, siklus gajian, notifikasi, hapus data, logout       |
| Cek Legalitas     | `/legality`         | Tiga kanal OJK, langkah WhatsApp, peringatan nama perusahaan   |
| Kalkulator        | `/calculator`       | Biaya pinjaman, persentase, setara hari Uang Aman              |

### 6.8 Pengaturan (`/settings`)

Ubah gaji, tanggal gajian, tabungan; hapus semua data.

---

## 7. Arsitektur

Pola **MVVM dengan Repository**, folder per fitur, dan **Riverpod** untuk state.

```text
View (widget)  ──watch──►  ViewModel (Notifier)  ──►  Repository  ──►  Drift / SharedPreferences
      ▲                          │
      └────────── state ─────────┘          Domain: kalkulator murni (tanpa Flutter)
```

### 7.1 Struktur folder

```text
upahku/
├─ AGENTS.md
├─ assets/fonts/                 # Inter
├─ lib/
│  ├─ main.dart
│  ├─ app/
│  │  ├─ app.dart                # MaterialApp.router
│  │  ├─ router.dart             # go_router + redirect
│  │  └─ theme/                  # app_colors.dart, app_text.dart, app_theme.dart
│  ├─ core/
│  │  ├─ format/rupiah.dart      # NumberFormat id_ID, tanpa desimal
│  │  ├─ params/app_params.dart  # nilai bawaan UMK, kontak OJK
│  │  └─ widgets/                # komponen bersama (Bagian 4.2)
│  ├─ domain/
│  │  ├─ models/                 # Expense, FixedCost, Bill, PayProfile
│  │  └─ calculators/            # safe_daily_amount.dart, loan_cost.dart, pay_cycle.dart
│  ├─ data/
│  │  ├─ db/                     # app_database.dart (Drift), tables
│  │  └─ repositories/           # expense_repo.dart, settings_repo.dart, bill_repo.dart
│  └─ features/
│     ├─ splash/      onboarding/      setup/
│     ├─ home/        expense/         legality/
│     └─ bills/       loan_calc/       rights/      settings/   # Rilis 2 dan 3
│        └─ (tiap fitur: view/ , viewmodel/)
└─ test/                         # cermin struktur lib/, fokus domain dan viewmodel
```

Aturan: `domain/` tidak boleh mengimpor Flutter. View tidak boleh mengakses Drift. ViewModel tidak membuat `Widget`.

### 7.2 Pemetaan ke pola kreasional (Sesi 6)

Pakai hanya jika ada kebutuhan nyata; materi Sesi 6 sendiri mengingatkan agar pola tidak dipakai berlebihan.

| Pola                 | Dipakai di UpahKu                                                                                                                                      | Catatan                                                                        |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------ |
| **Singleton**        | `AppDatabase` dan layanan parameter: satu instance untuk seluruh aplikasi                                                                              | Di Riverpod cukup `Provider` yang membuat satu instance                        |
| **Factory Method**   | `PayCycle.forPattern(PayPattern.monthly)` yang mengembalikan perhitungan siklus. Rilis 2 menambah `twiceMonthly` dan `weekly` tanpa mengubah pemanggil | Alasan kuat memakai pola ini                                                   |
| **Builder**          | `BudgetPlanBuilder` yang menyusun rencana langkah demi langkah (gaji, biaya tetap, tabungan, lalu `build()`), dipakai layar Setup                      | Berguna karena objeknya bertahap                                               |
| **Prototype**        | `copyWith` pada model tak-berubah (`Expense`, `Bill`) dan menyalin tagihan bulanan                                                                     | Cukup `copyWith`, tidak perlu antarmuka khusus                                 |
| **Abstract Factory** | Tidak dipakai                                                                                                                                          | Tidak ada keluarga objek yang perlu pabrik; sebutkan alasannya saat presentasi |

### 7.3 Penyimpanan

| Data                                                     | Tempat                                                          | Alasan                                                                   |
| -------------------------------------------------------- | --------------------------------------------------------------- | ------------------------------------------------------------------------ |
| Akun pengguna                                            | **Drift (SQLite)** (tabel `Users`)                              | Akun lokal, tanpa server atau cloud                                      |
| Pengeluaran, biaya tetap, tagihan                        | **Drift (SQLite)**                                              | Inti aplikasi adalah penjumlahan per hari, kategori, dan rentang tanggal |
| Gaji, tanggal gajian, persen tabungan, status onboarding | **SharedPreferences**                                           | Pengaturan kecil                                                         |
| Parameter (UMK, kontak OJK, tanggal pembaruan)           | Nilai bawaan di kode, lalu **Firebase Remote Config** (Rilis 2) | Berubah tanpa rilis ulang                                                |

Rencana tabel Drift (sesuaikan nama kolom saat implementasi):

| Tabel         | Kolom                                                                                         |
| ------------- | --------------------------------------------------------------------------------------------- |
| `expenses`    | `id`, `tanggal` (UTC, hari), `nominal` (integer Rupiah), `kategori`, `catatan`, `dibuat_pada` |
| `fixed_costs` | `id`, `nama`, `jenis` (kos, kiriman, cicilan, lainnya), `nominal`                             |
| `bills`       | `id`, `nama`, `nominal`, `jatuh_tempo`, `ulang_bulanan`, `lunas`, `tanggal_lunas`             |

Simpan uang sebagai **integer Rupiah**, jangan `double`.

---

## 8. Rencana kerja bertahap

Aturan kerja: selesaikan satu fase, jalankan aplikasi, `flutter analyze`, `flutter test`, lalu commit. Perkiraan waktu mengikuti Bagian 5.4 proposal dan jadwal AFL.

| Fase | Fokus                                                                         | Kira-kira  | Terkait           |
| ---- | ----------------------------------------------------------------------------- | ---------- | ----------------- |
| 0    | Instalasi alat                                                                | 1 hari     | ,                 |
| 1    | Proyek, tema, router (tanpa data)                                             | 1-2 hari   | Sesi 6 (widget)   |
| 2    | Enam layar MVP, data contoh statis                                            | 3-4 hari   | ,                 |
| 3    | Kalkulator domain dan unit test                                               | 2 hari     | AFL 3 (awal)      |
| 4    | Drift, Repository, ViewModel (MVVM)                                           | 4-5 hari   | **AFL 2, 2 Des**  |
| 5    | Poles: validasi, kondisi kosong, aksesibilitas                                | 2 hari     | ,                 |
| 6    | Rilis 2: tagihan, notifikasi, kalkulator pinjaman, Remote Config, Crashlytics | 1-2 minggu | ,                 |
| 7    | Pengujian akhir, APK rilis                                                    | 3-4 hari   | **AFL 3, 16 Des** |

### Fase 0: Alat

Selesaikan Bagian 2. Selesai jika `flutter doctor -v` bersih dan Antigravity bisa menjalankan analyzer lewat agen.

### Fase 1: Proyek dan fondasi tampilan

```bash
flutter create --org id.upahku --platforms=android upahku
cd upahku
flutter pub add flutter_riverpod go_router intl shared_preferences url_launcher
flutter pub add --dev flutter_lints mocktail
git init && git add . && git commit -m "Proyek awal"
```

Tugas: unduh Inter ke `assets/fonts/` dan daftarkan di `pubspec.yaml`, buat `app_theme.dart` dari token Bagian 4.1, buat `router.dart` berisi semua rute Bagian 5 dengan layar kosong, buat komponen bersama (Bagian 4.2).

Prompt untuk agen:

```text
Proyek Flutter ini bernama UpahKu (lihat README.md dan AGENTS.md). Kerjakan Fase 1:
1. Buat lib/app/theme dengan ThemeData Material 3 memakai token warna dan tipografi di README Bagian 4.1, font Inter dari assets.
2. Buat lib/app/router.dart dengan go_router untuk rute di README Bagian 5, tiap layar sementara berisi Scaffold dengan judul.
3. Buat komponen di lib/core/widgets: PrimaryButton, SecondaryButton, AppCard, MoneyInput, CategoryChip.
Jangan menambah paket lain. Jalankan flutter analyze dan perbaiki semua peringatan.
```

Selesai jika aplikasi berjalan di emulator, tema terlihat benar, dan semua rute bisa dibuka.

### Fase 2: Enam layar MVP dengan data contoh

Bangun layar sesuai Bagian 6.1-6.6 dan cocokkan dengan desain UI. Gunakan angka contoh yang ditulis langsung (hard-coded) dulu. Tujuannya tampilan, bukan logika.

Prompt untuk agen (satu per layar):

```text
Buat layar Beranda di lib/features/home/view/home_view.dart sesuai README Bagian 6.4 dan desain UI.
Pakai komponen di lib/core/widgets dan token tema, jangan menulis warna atau ukuran mentah.
Data sementara: uang aman hari ini Rp42.073 dari batas Rp74.073, terpakai Rp32.000, gajian 9 hari lagi, tabungan Rp535.798.
Pastikan tidak ada overflow di lebar 360 dp dan teks tetap terbaca di skala font 1.3.
```

Selesai jika keenam layar tampil sesuai desain, navigasi berjalan sesuai Bagian 5, dan tidak ada overflow di layar kecil.

### Fase 3: Logika inti dan unit test

Tulis perhitungan sebagai **fungsi murni di `domain/calculators`**, lalu uji. Jangan diserahkan ke model AI.

Kasus uji wajib (dari proposal):

| Kasus                                                                                  | Hasil yang diharapkan                                               |
| -------------------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| Gaji 5.357.982, kos 1.800.000, kiriman 500.000, cicilan 300.000, tabungan 10%, 30 hari | Tabungan 535.798, sisa 2.222.184, Uang Aman Harian **74.073**       |
| Pinjam 1.000.000, kembali 1.300.000, 14 hari                                           | Biaya 300.000, 30%, setara sekitar **782%** per tahun               |
| Biaya tetap melebihi gaji                                                              | Uang Aman Harian 0 dan peringatan, bukan angka negatif              |
| Tanggal gajian hari ini                                                                | Sisa hari dihitung sebagai satu hari penuh, tidak ada pembagian nol |
| Tanggal gajian 31 pada bulan 30 hari                                                   | Dipakai hari terakhir bulan                                         |
| Tabungan 0%                                                                            | Seluruh sisa gaji dibagi rata                                       |

Rumus: `Uang Aman Harian = (gaji − biaya tetap − tabungan) ÷ jumlah hari sampai gajian berikutnya`, dibulatkan ke Rupiah terdekat. Sisa uang aman hari ini yang tidak terpakai terbawa ke hari berikutnya.

### Fase 4: Drift, Repository, dan ViewModel (AFL 2)

```bash
flutter pub add drift drift_flutter path_provider
flutter pub add --dev drift_dev build_runner
dart run build_runner build --delete-conflicting-outputs
```

Ikuti dokumentasi Drift terbaru untuk pengaturan koneksi. Tugas: tabel `expenses`, `fixed_costs`, `bills`; `ExpenseRepository` dan `SettingsRepository`; ViewModel (`Notifier` atau `AsyncNotifier`) untuk Setup, Beranda, dan Catat; hubungkan View ke ViewModel dan hapus data contoh.

Selesai jika mencatat pengeluaran mengubah angka di Beranda seketika dan data tetap ada setelah aplikasi ditutup dan dibuka lagi, tanpa internet.

### Fase 5: Poles

Validasi pesan galat, kondisi kosong (belum ada catatan), status memuat dan galat dengan `AsyncValue`, konfirmasi hapus, semantics untuk pembaca layar, dan uji di ponsel asli dengan font diperbesar.

Cek Legalitas: tambahkan di `AndroidManifest.xml` (di dalam `<manifest>`):

```xml
<queries>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
  <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
</queries>
```

Format tautan: WhatsApp `https://wa.me/6281157157157`, telepon `tel:157`, situs `https://www.ojk.go.id`. Buka dengan `url_launcher` dan tampilkan pesan jika gagal dibuka.

### Fase 6: Rilis 2

```bash
flutter pub add flutter_local_notifications timezone fl_chart
flutter pub add firebase_core firebase_remote_config firebase_crashlytics
dart pub global activate flutterfire_cli
flutterfire configure
```

Urutan: (1) Tagihan dan pengingat H-3 dan H-1, (2) Peringatan dini (aktif setelah minimal 3 hari data, notifikasi maksimal sekali sehari), (3) Kalkulator Biaya Pinjaman, (4) pola gajian dua kali sebulan dan mingguan lewat Factory Method, (5) Remote Config dengan nilai bawaan tertanam, (6) Crashlytics.

Titik tersulit (Bagian 5.5 proposal): notifikasi terjadwal di Android dibatasi mode hemat baterai dan izin notifikasi (Android 13 ke atas). Uji di beberapa ponsel, bukan hanya emulator.

### Fase 7: Pengujian dan rilis (AFL 3)

Unit test untuk semua kalkulator dan ViewModel (`flutter test`), widget test untuk Setup dan Catat, lalu:

```bash
flutter build apk --release
```

Uji APK di ponsel asli, ubah ikon dan nama aplikasi, dan pastikan tidak ada izin SMS, kontak, atau rekening bank.

---

## 9. Isi `AGENTS.md` (simpan di root proyek)

```markdown
# UpahKu: aturan proyek

- Flutter (Dart), target Android dulu. Arsitektur MVVM dengan Repository, folder per fitur.
- State: Riverpod (Notifier/AsyncNotifier). Navigasi: go_router. DB: Drift. Pengaturan kecil: SharedPreferences.
- Tidak ada server atau cadangan cloud. Akun bersifat lokal di perangkat; data keuangan hanya di perangkat.
- Uang disimpan sebagai integer Rupiah, bukan double. Format lewat core/format/rupiah.dart.
- Perhitungan keuangan adalah fungsi murni di lib/domain/calculators dan wajib punya unit test. Jangan memakai AI untuk menghitung.
- Tidak boleh menulis warna, ukuran, atau radius mentah di layar; pakai token di lib/app/theme.
- View tidak boleh mengakses Drift; ViewModel tidak membuat widget; domain tidak mengimpor Flutter.
- Cek Legalitas tidak memakai API dan tidak memberi vonis legal/ilegal; arahkan ke kanal resmi OJK.
- Semua teks antarmuka berbahasa Indonesia.
- Tiap perubahan: jalankan flutter analyze dan flutter test sebelum commit.
- Tambah paket hanya bila diminta, lewat flutter pub add.
```

---

## 10. Daftar periksa

**Sebelum menyebut MVP selesai**

- [ ] Splash, Cover, Daftar, Masuk, Lupa kata sandi, Onboarding, Setup, Beranda, Catat, Riwayat, Ubah/Hapus, Tagihan, Peringatan, Notifikasi, Akun, Cek Legalitas, dan Kalkulator sesuai desain
- [ ] Akun lokal bekerja tanpa server dan data tetap ada setelah logout/masuk ulang
- [ ] Uang Aman Harian contoh proposal menghasilkan **74.073**
- [ ] Mencatat pengeluaran bekerja saat mode pesawat
- [ ] Data tetap ada setelah aplikasi dimatikan
- [ ] Tiga tombol Cek Legalitas membuka WhatsApp, panggilan, dan peramban
- [ ] Tidak ada overflow di lebar 360 dp dan font diperbesar
- [ ] `flutter analyze` bersih dan `flutter test` hijau
- [ ] Nomor OJK dan tanggal panduan diverifikasi ke sumber resmi

**Masalah umum**

| Gejala                                             | Tindakan                                                                  |
| -------------------------------------------------- | ------------------------------------------------------------------------- |
| `flutter doctor` mengeluh lisensi Android          | `flutter doctor --android-licenses`                                       |
| Kode Drift tidak ditemukan (`*.g.dart` hilang)     | `dart run build_runner build --delete-conflicting-outputs`                |
| Tombol WhatsApp atau telepon tidak membuka apa pun | Cek blok `<queries>` di `AndroidManifest.xml` (Fase 5)                    |
| Notifikasi tidak muncul di HP tertentu             | Cek izin notifikasi dan pengecualian mode hemat baterai                   |
| Agen mengubah banyak file sekaligus                | Batalkan, perkecil tugas per prompt, dan commit lebih sering              |
| Antigravity gagal memuat ekstensi                  | Coba lagi nanti; unduh ekstensi Dart dan Flutter secara manual jika perlu |

---

## 11. Sumber

- Proposal: `Mobile_App_Proposal_Upahku_Fahrurzaky.docx` (Bagian 3-6)
- Materi: Sesi 6, Design Pattern: Creational Pattern (UCO E-Learning)
- Flutter dan Antigravity: <https://docs.flutter.dev/ai/antigravity>, <https://docs.flutter.dev/install>
- Dart dan Flutter MCP server: <https://docs.flutter.dev/ai/get-started>
