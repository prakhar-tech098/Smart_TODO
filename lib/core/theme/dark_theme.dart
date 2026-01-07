import 'package:flutter/material.dart';

class DarkTheme {
  static final ThemeData theme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900

    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF2DD4BF),    // Teal 400
      secondary: Color(0xFF94A3B8),  // Slate 400
      surface: Color(0xFF1E293B),    // Slate 800
      onSurface: Color(0xFFF8FAFC),  // Slate 50
    ),

    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: Color(0xFFF8FAFC)),
      bodySmall: TextStyle(color: Color(0xFF94A3B8)),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Color(0xFFF8FAFC)),
      titleTextStyle: TextStyle(
        color: Color(0xFFF8FAFC),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),

    cardTheme: CardTheme(
      color: const Color(0xFF1E293B),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF1E293B),
      modalBackgroundColor: Color(0xFF1E293B),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E293B),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2DD4BF), width: 2),
      ),
      hintStyle: TextStyle(color: Colors.grey.shade500),
    ),

    timePickerTheme: TimePickerThemeData(
      backgroundColor: const Color(0xFF1E293B),
      hourMinuteTextColor: const Color(0xFFF8FAFC),
      dayPeriodTextColor: const Color(0xFF94A3B8),
      dialHandColor: const Color(0xFF0F766E),
      dialBackgroundColor: const Color(0xFF0F172A),
      hourMinuteColor: const Color(0xFF0F172A),
    ),
  );
}