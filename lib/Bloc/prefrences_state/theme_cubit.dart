import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'theme_state.dart';
import '../../data/services/preferences_service.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final PreferencesService _preferencesService = PreferencesService();

  ThemeCubit() : super(_createInitialState());

  static ThemeState _createInitialState() {
    return ThemeState(
      themeMode: AppThemeMode.dark,
      lightTheme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
    );
  }

  static ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: const Color(0xFF7A3BE6),
      scaffoldBackgroundColor: Colors.white,
      cardColor: const Color(0xFFF5F5F5),
      textTheme: GoogleFonts.montserratTextTheme(),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF7A3BE6),
        secondary: Color(0xFF9F7EDB),
        surface: Color(0xFFF5F5F5),
        background: Colors.white,
        error: Color(0xFFE74C3C),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF1A1A1A),
        onBackground: Color(0xFF1A1A1A),
        onError: Colors.white,
        surfaceVariant: Color(0xFFE8E8E8),
        onSurfaceVariant: Color(0xFF666666),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1A1A1A),
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF1A1A1A)),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFFF5F5F5),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF7A3BE6), width: 2),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFFF5F5F5),
        selectedItemColor: Color(0xFF7A3BE6),
        unselectedItemColor: Color(0xFF999999),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  static ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF7A3BE6),
      scaffoldBackgroundColor: const Color(0xFF0B0B0D),
      cardColor: const Color(0xFF121216),
      textTheme: GoogleFonts.montserratTextTheme(ThemeData.dark().textTheme),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF7A3BE6),
        secondary: Color(0xFF9F7EDB),
        surface: Color(0xFF121216),
        background: Color(0xFF0B0B0D),
        error: Color(0xFFE74C3C),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
        onBackground: Colors.white,
        onError: Colors.white,
        surfaceVariant: Color(0xFF1E1E1E),
        onSurfaceVariant: Color(0xFFB0B0B0),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B0B0D),
        foregroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF121216),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF121216),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1E1E).withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF7A3BE6), width: 2),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: Color(0xFF7A3BE6),
        unselectedItemColor: Color(0xFF666666),
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  /// Load theme preference from database (called after login)
  Future<void> loadThemePreference() async {
    try {
      final prefs = await _preferencesService.loadPreferences();
      if (prefs != null && prefs.containsKey('theme')) {
        final theme = prefs['theme'];
        if (theme == 'Light') {
          emit(state.copyWith(themeMode: AppThemeMode.light));
        } else if (theme == 'System') {
          emit(state.copyWith(themeMode: AppThemeMode.system));
        } else {
          emit(state.copyWith(themeMode: AppThemeMode.dark));
        }
      }
    } catch (e) {
      // Keep default theme if loading fails
    }
  }

  /// Set theme mode and save to database
  Future<void> setThemeMode(AppThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));

    // Save to database
    String themeString;
    switch (mode) {
      case AppThemeMode.light:
        themeString = 'Light';
        break;
      case AppThemeMode.dark:
        themeString = 'Dark';
        break;
      case AppThemeMode.system:
        themeString = 'System';
        break;
    }
    await _preferencesService.saveTheme(themeString);
  }

  /// Toggle between light and dark theme
  Future<void> toggleTheme() async {
    final newMode = state.themeMode == AppThemeMode.dark
        ? AppThemeMode.light
        : AppThemeMode.dark;
    await setThemeMode(newMode);
  }
}
