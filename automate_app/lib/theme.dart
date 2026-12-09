import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF07080B);
  static const surface = Color(0xFF111319);
  static const surfaceAlt = Color(0xFF171A22);
  static const border = Color(0xFF262A35);
  static const red = Color(0xFFE11D3A);
  static const redDark = Color(0xFF9E1228);
  static const green = Color(0xFF22C55E);
  static const gold = Color(0xFFF5B83D);
  static const text = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFF9AA0AE);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.red,
      surface: AppColors.surface,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceAlt,
      contentTextStyle: const TextStyle(color: AppColors.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.red : null),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
  );
}
