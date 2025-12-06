import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(LocaleState.initial()) {
    _loadLocalePreference();
  }

  void _loadLocalePreference() {
    // In a real app, load from SharedPreferences
    // For now, default to English
    emit(const LocaleState(locale: Locale('en')));
  }

  void setLocale(Locale locale) {
    emit(LocaleState(locale: locale));
    // In a real app, save to SharedPreferences
  }

  void setLanguageCode(String languageCode) {
    setLocale(Locale(languageCode));
  }
}
