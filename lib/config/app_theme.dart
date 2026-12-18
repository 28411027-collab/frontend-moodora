// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const ink = Color(0xff262620),
    sun = Color(0xffffda5c),
    paper = Color(0xfffffefa),
    mist = Color(0xfff4f4ef),
    muted = Color(0xff696963),
    line = Color(0xffeaeae5);

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    splashFactory: InkRipple.splashFactory,
    scaffoldBackgroundColor: paper,
    dividerColor: line,
    colorScheme: ColorScheme.fromSeed(seedColor: sun).copyWith(
      primary: ink,
      onPrimary: Colors.white,
      surface: paper,
      onSurface: ink,
      secondaryContainer: sun,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        backgroundColor: ink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: mist,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
    ),
  );
}
