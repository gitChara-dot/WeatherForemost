import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color brandBlue = Color(0xFF007AFF);
  static const Color appBarBlack = Color(0xFF000000);
  static const Color lightWeatherBadge = Color(0xFFD6ECFF);
  static const Color darkWeatherBadge = Color(0xFF1A3552);

  static ThemeData get lightTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: brandBlue,
          brightness: Brightness.light,
        ).copyWith(
          primary: brandBlue,
          onPrimary: Colors.white,
          primaryContainer: lightWeatherBadge,
          onPrimaryContainer: const Color(0xFF1A1A1A),
          surface: Colors.white,
          onSurface: const Color(0xFF1F2937),
          outline: const Color(0xFF9CA3AF),
          outlineVariant: const Color(0xFFD1D5DB),
        );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: Colors.white,
      disabledButtonBackground: const Color(0xFF9E9E9E),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: brandBlue,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF4DA3FF),
          onPrimary: Colors.white,
          primaryContainer: darkWeatherBadge,
          onPrimaryContainer: const Color(0xFFE5F2FF),
          surface: const Color(0xFF1E1E1E),
          onSurface: const Color(0xFFF3F4F6),
          outline: const Color(0xFF6B7280),
          outlineVariant: const Color(0xFF374151),
        );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFF121212),
      disabledButtonBackground: const Color(0xFF4B5563),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color disabledButtonBackground,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: appBarBlack,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: disabledButtonBackground,
          disabledForegroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        floatingLabelStyle: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.outline,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }
}
