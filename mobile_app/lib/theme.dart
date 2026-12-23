import 'package:flutter/material.dart';

class Brand {
  static const background = Color(0xFFF5F0E8);
  static const surface = Color(0xFFEAE2D5);
  static const paper = Color(0xFFFFFFFF);
  static const accent = Color(0xFFC58A3A);
  static const text = Color(0xFF24211E);
  static const muted = Color(0xFF77716A);
  static const border = Color(0xFFDED5C8);
  static const darkBackground = Color(0xFF171512);
  static const darkSurface = Color(0xFF24211E);
  static const darkText = Color(0xFFF5F0E8);
  static const darkMuted = Color(0xFFB8AFA3);
  static const green = Color(0xFF467253);
  static const amber = Color(0xFFA66C19);
  static const red = Color(0xFFA9443D);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: Brand.accent,
    onPrimary: Brand.darkBackground,
    secondary: Brand.surface,
    onSecondary: Brand.text,
    surface: Brand.paper,
    onSurface: Brand.text,
    error: Brand.red,
    onError: Brand.darkText,
  );
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(4),
    borderSide: const BorderSide(color: Brand.border),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Brand.background,
    cardColor: Brand.paper,
    dividerColor: Brand.border,
    fontFamily: 'sans-serif',
    textTheme: const TextTheme(
      titleLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: Brand.text),
      headlineMedium: TextStyle(
          fontFamily: 'serif',
          fontSize: 29,
          fontWeight: FontWeight.w500,
          color: Brand.text),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Brand.background,
      foregroundColor: Brand.text,
      centerTitle: false,
      elevation: 0,
      titleTextStyle: TextStyle(
          color: Brand.text,
          fontFamily: 'serif',
          fontSize: 20,
          fontWeight: FontWeight.w500),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Brand.paper,
      hintStyle: const TextStyle(color: Brand.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: Brand.accent, width: 1.2)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Brand.darkBackground,
        foregroundColor: Brand.darkText,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Brand.text,
        minimumSize: const Size(44, 44),
        side: const BorderSide(color: Brand.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Brand.background,
      indicatorColor: Brand.surface,
      labelTextStyle: MaterialStateProperty.resolveWith((states) => TextStyle(
            color: states.contains(MaterialState.selected)
                ? Brand.text
                : Brand.muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          )),
      iconTheme: MaterialStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(MaterialState.selected)
                ? Brand.accent
                : Brand.muted,
          )),
    ),
  );
}
