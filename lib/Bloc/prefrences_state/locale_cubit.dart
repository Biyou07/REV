import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'locale_state.dart';
import '../../data/services/preferences_service.dart';

class LocaleCubit extends Cubit<LocaleState> {
  final PreferencesService _preferencesService = PreferencesService();

  LocaleCubit() : super(LocaleState.initial());

  /// Load locale preference from database (called after login)
  Future<void> loadLocalePreference() async {
    try {
      final prefs = await _preferencesService.loadPreferences();
      if (prefs != null && prefs.containsKey('language')) {
        final language = prefs['language'] ?? 'en';
        emit(LocaleState(locale: Locale(language)));
      }
    } catch (e) {
      // Keep default locale if loading fails
    }
  }

  /// Set locale and save to database
  Future<void> setLocale(Locale locale) async {
    emit(LocaleState(locale: locale));

    // Save to database
    await _preferencesService.saveLanguage(locale.languageCode);
  }

  /// Set language by language code
  Future<void> setLanguageCode(String languageCode) async {
    await setLocale(Locale(languageCode));
  }
}
