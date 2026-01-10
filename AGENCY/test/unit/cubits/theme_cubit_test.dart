import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../lib/BLOC/preferences/theme_cubit.dart';
import '../../../lib/BLOC/preferences/theme_state.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('ThemeCubit', () {
    late ThemeCubit themeCubit;
    late MockPreferencesService mockPreferencesService;

    setUp(() {
      mockPreferencesService = MockPreferencesService();
      themeCubit = ThemeCubit(mockPreferencesService);
    });

    tearDown(() {
      themeCubit.close();
    });

    test('initial state has dark theme mode', () {
      expect(themeCubit.state.themeMode, ThemeMode.dark);
    });

    group('setThemeMode', () {
      blocTest<ThemeCubit, ThemeState>(
        'switches to light mode and saves preference',
        build: () {
          when(() => mockPreferencesService.saveTheme(any()))
              .thenAnswer((_) async => {});
          return themeCubit;
        },
        act: (cubit) => cubit.setThemeMode(ThemeMode.light),
        expect: () => [
          isA<ThemeState>().having((s) => s.themeMode, 'themeMode', ThemeMode.light),
        ],
        verify: (_) {
          verify(() => mockPreferencesService.saveTheme('light')).called(1);
        },
      );

      blocTest<ThemeCubit, ThemeState>(
        'switches to system mode and saves preference',
        build: () {
          when(() => mockPreferencesService.saveTheme(any()))
              .thenAnswer((_) async => {});
          return themeCubit;
        },
        act: (cubit) => cubit.setThemeMode(ThemeMode.system),
        expect: () => [
          isA<ThemeState>().having((s) => s.themeMode, 'themeMode', ThemeMode.system),
        ],
        verify: (_) {
          verify(() => mockPreferencesService.saveTheme('system')).called(1);
        },
      );
    });

    group('loadThemePreference', () {
      blocTest<ThemeCubit, ThemeState>(
        'loads light theme from preferences',
        build: () {
          when(() => mockPreferencesService.loadPreferences())
              .thenAnswer((_) async => {'theme': 'light'});
          return themeCubit;
        },
        act: (cubit) => cubit.loadThemePreference(),
        expect: () => [
          isA<ThemeState>().having((s) => s.themeMode, 'themeMode', ThemeMode.light),
        ],
      );

      blocTest<ThemeCubit, ThemeState>(
        'keeps default when no preference saved',
        build: () {
          when(() => mockPreferencesService.loadPreferences())
              .thenAnswer((_) async => null);
          return themeCubit;
        },
        act: (cubit) => cubit.loadThemePreference(),
        expect: () => [],
      );
    });
  });
}
