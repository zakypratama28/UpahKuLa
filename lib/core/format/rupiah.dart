import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final NumberFormat _rupiahPattern = NumberFormat.decimalPattern('id_ID');

/// Format nominal Rupiah tanpa desimal, misalnya 74073 menjadi `Rp74.073`.
String formatRupiah(int amount) {
  final sign = amount < 0 ? '-' : '';
  return '${sign}Rp${_rupiahPattern.format(amount.abs())}';
}

/// Format angka untuk isian uang, tanpa awalan `Rp`.
String formatRupiahInput(int amount) => _rupiahPattern.format(amount.abs());

/// Membaca isian seperti `Rp 5.357.982` menjadi 5357982.
int parseRupiah(String text) {
  final trimmed = text.trim();
  final isNegative = trimmed.startsWith('-');
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  final value = int.tryParse(digits) ?? 0;
  return isNegative ? -value : value;
}

/// Memformat isian uang sambil mengetik dan menjaga kursor di akhir teks.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue();
    }
    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final value = int.tryParse(digits) ?? 0;
    final formatted = formatRupiahInput(value);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
