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
