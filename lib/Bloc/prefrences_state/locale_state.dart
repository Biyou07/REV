import 'package:flutter/material.dart';

class LocaleState {
  final Locale locale;

  const LocaleState({
    required this.locale,
  });

  LocaleState copyWith({
    Locale? locale,
  }) {
    return LocaleState(
      locale: locale ?? this.locale,
    );
  }

  factory LocaleState.initial() {
    return const LocaleState(locale: Locale('en'));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocaleState && other.locale == locale;
  }

  @override
  int get hashCode => locale.hashCode;
}

