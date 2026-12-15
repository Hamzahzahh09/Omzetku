import 'package:flutter/material.dart';

/// Material 3 light and dark themes for the app.
///
/// Text sizes come from the default text theme, so they follow the system
/// font scale.
abstract final class AppTheme {
  static const Color _seedColor = Color(0xFF2E7D32);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      // Keeps touch targets at least 48 dp.
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
