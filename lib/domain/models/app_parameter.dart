class AppParameter {
  const AppParameter({
    required this.umkLabel,
    required this.umkAmount,
    required this.ojkPhoneDisplay,
    required this.ojkPhoneUrl,
    required this.ojkWhatsappDisplay,
    required this.ojkWhatsappUrl,
    required this.ojkWebsiteUrl,
    required this.updatedAt,
  });

  final String umkLabel;
  final int umkAmount;
  final String ojkPhoneDisplay;
  final String ojkPhoneUrl;
  final String ojkWhatsappDisplay;
  final String ojkWhatsappUrl;
  final String ojkWebsiteUrl;
  final String updatedAt;

  AppParameter copyWith({
    String? umkLabel,
    int? umkAmount,
    String? ojkPhoneDisplay,
    String? ojkPhoneUrl,
    String? ojkWhatsappDisplay,
    String? ojkWhatsappUrl,
    String? ojkWebsiteUrl,
    String? updatedAt,
  }) {
    return AppParameter(
      umkLabel: umkLabel ?? this.umkLabel,
      umkAmount: umkAmount ?? this.umkAmount,
      ojkPhoneDisplay: ojkPhoneDisplay ?? this.ojkPhoneDisplay,
      ojkPhoneUrl: ojkPhoneUrl ?? this.ojkPhoneUrl,
      ojkWhatsappDisplay: ojkWhatsappDisplay ?? this.ojkWhatsappDisplay,
      ojkWhatsappUrl: ojkWhatsappUrl ?? this.ojkWhatsappUrl,
      ojkWebsiteUrl: ojkWebsiteUrl ?? this.ojkWebsiteUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
