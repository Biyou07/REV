import 'package:flutter/material.dart';

class LocaleState {
  final Locale locale;

  const LocaleState({required this.locale});

  factory LocaleState.initial() {
    return const LocaleState(locale: Locale('en'));
  }
}
