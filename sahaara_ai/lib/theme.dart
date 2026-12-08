import 'package:flutter/material.dart';

class Palette {
  static const teal = Color(0xFF0E5A63);
  static const tealMid = Color(0xFF1B8A8F);
  static const mist = Color(0xFFE8F4F2);
  static const sky = Color(0xFFD3EAF2);
  static const marigold = Color(0xFFF4A93A);
  static const amberDark = Color(0xFFB86F00);
  static const coral = Color(0xFFE4684F);
  static const rose = Color(0xFFC94F6D);
  static const leaf = Color(0xFF2E9E6B);
  static const ink = Color(0xFF14313A);
  static const inkSoft = Color(0xFF5B737A);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.teal,
    primary: Palette.teal,
    secondary: Palette.marigold,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: c, width: w),
      );
  return base.copyWith(
    scaffoldBackgroundColor: Palette.mist,
    textTheme: base.textTheme.apply(
      bodyColor: Palette.ink,
      displayColor: Palette.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF4FAF9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: const TextStyle(fontSize: 17, color: Palette.inkSoft),
      border: border(const Color(0xFFCFE3E1), 1.5),
      enabledBorder: border(const Color(0xFFCFE3E1), 1.5),
      focusedBorder: border(Palette.tealMid, 2.5),
      errorBorder: border(Palette.coral, 2),
      focusedErrorBorder: border(Palette.coral, 2.5),
      errorStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 54),
        foregroundColor: Palette.teal,
        side: const BorderSide(color: Palette.tealMid, width: 1.8),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.teal,
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.ink,
      contentTextStyle: const TextStyle(fontSize: 16, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
