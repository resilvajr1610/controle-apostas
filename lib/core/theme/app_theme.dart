import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF166534)),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colors.white,
      groupAlignment: -0.85,
    ),
  );
}
