import 'package:material_ui/material_ui.dart';

/// MGARH brand palette. Blue is the primary brand color, orange the accent.
/// Every widget reads colors from the theme (or these constants) instead of
/// hard-coding hex values.
class AppColors {
  const AppColors._();

  static const Color brandBlue = Color(0xFF1D4ED8);
  static const Color brandBlueDark = Color(0xFF1E3A8A);
  static const Color brandBlueSoft = Color(0xFFE8EEFF);
  static const Color brandOrange = Color(0xFFF97316);
  static const Color brandOrangeSoft = Color(0xFFFFF1E6);

  static const Color lightBackground = Color(0xFFF7F9FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF52627A);

  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF131C2E);
  static const Color darkBorder = Color(0xFF263247);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFFA9B6C9);

  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color danger = Color(0xFFB91C1C);
  static const Color info = Color(0xFF0369A1);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[brandBlueDark, brandBlue],
  );
}
