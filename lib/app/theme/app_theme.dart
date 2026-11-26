import 'package:flutter/material.dart';

import 'theme_factory.dart';

abstract final class AppTheme {
  static ThemeData get light => const ThemeFactory().light();

  static ThemeData get dark => const ThemeFactory().dark();
}
