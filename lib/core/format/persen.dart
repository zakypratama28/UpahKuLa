String formatAngkaDesimal(double value, {int desimal = 0}) {
  final fixed = value.toStringAsFixed(desimal);
  final negative = fixed.startsWith('-');
  final parts = (negative ? fixed.substring(1) : fixed).split('.');
  final whole = _withThousands(parts.first);
  final fraction = parts.length > 1 ? parts[1] : '';
  final text = fraction.isEmpty ? whole : '$whole,$fraction';
  return negative ? '-$text' : text;
}

String formatPersen(double value, {int desimal = 0}) {
  return '${formatAngkaDesimal(value, desimal: desimal)}%';
}

String _withThousands(String digits) {
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write('.');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}
