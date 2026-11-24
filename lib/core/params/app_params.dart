/// Nilai bawaan yang nantinya dapat dipindahkan ke Remote Config.
abstract final class AppParams {
  static const appName = 'UpahKu';
  static const tagline = 'Gajimu, sampai gajian.';
  static const privacyNote =
      'Akun dan data tersimpan di perangkat ini. Tanpa server.';
  static const ojkWhatsappDisplay = '081-157-157-157';
  static const ojkWhatsappUrl = 'https://wa.me/6281157157157';
  static const ojkPhoneDisplay = '157';
  static const ojkPhoneUrl = 'tel:157';
  static const ojkWebsiteUrl = 'https://www.ojk.go.id';
  static const panduanDiperbarui = '15 Nov 2026';
  static const appVersion = '1.0.0';

  /// Acuan upah minimum yang dipakai sebagai contoh di layar setup.
  static const umkLabel = 'UMK Batam 2026';
  static const umkAmount = 5357982;

  static const dailyReminderHour = 20;
  static const billReminderHour = 7;

  static const defaultSavingsPercent = 10;
  static const savingsOptions = <int>[0, 5, 10, 20];
}
