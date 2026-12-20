import 'package:flutter/material.dart';

/// JetBrains Mono uygulamanın içine gömülüdür (assets/fonts). Açılışta Google
/// sunucularından font indirilmez; uygulama çevrimdışı da aynı görünür.
class AppTypography {
  static const String fontFamily = 'JetBrainsMono';

  static TextTheme get textTheme {
    return ThemeData.dark().textTheme.apply(fontFamily: fontFamily).copyWith(
          bodyLarge: const TextStyle(fontFamily: fontFamily, fontSize: 16),
          bodyMedium: const TextStyle(fontFamily: fontFamily, fontSize: 14),
          titleLarge: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        );
  }
}
