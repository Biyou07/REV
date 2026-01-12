import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../lib/BLOC/preferences/locale_cubit.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('LocaleCubit', () {
    late LocaleCubit localeCubit;
    late MockPreferencesService mockPreferencesService;

    setUp(() {
      mockPreferencesService = MockPreferencesService();
      localeCubit = LocaleCubit(mockPreferencesService);
    });

    tearDown(() {
      localeCubit.close();
    });

    test('initial state is English locale', () {
      expect(localeCubit.state, const Locale('en'));
    });

    group('changeLocale', () {
      blocTest<LocaleCubit, Locale>(
        'changes to French and saves preference',
        build: () {
          when(() => mockPreferencesService.saveLanguage(any()))
              .thenAnswer((_) async => {});
          return localeCubit;
        },
        act: (cubit) => cubit.changeLocale(const Locale('fr')),
        expect: () => [const Locale('fr')],
        verify: (_) {
          verify(() => mockPreferencesService.saveLanguage('fr')).called(1);
        },
      );

      blocTest<LocaleCubit, Locale>(
        'changes to Arabic and saves preference',
        build: () {
          when(() => mockPreferencesService.saveLanguage(any()))
              .thenAnswer((_) async => {});
          return localeCubit;
        },
        act: (cubit) => cubit.changeLocale(const Locale('ar')),
        expect: () => [const Locale('ar')],
        verify: (_) {
          verify(() => mockPreferencesService.saveLanguage('ar')).called(1);
        },
      );
    });

    group('loadLocalePreference', () {
      blocTest<LocaleCubit, Locale>(
        'loads French locale from preferences',
        build: () {
          when(() => mockPreferencesService.loadPreferences())
              .thenAnswer((_) async => {'language': 'fr'});
          return localeCubit;
        },
        act: (cubit) => cubit.loadLocalePreference(),
        expect: () => [const Locale('fr')],
      );

      blocTest<LocaleCubit, Locale>(
        'keeps default when no preference saved',
        build: () {
          when(() => mockPreferencesService.loadPreferences())
              .thenAnswer((_) async => null);
          return localeCubit;
        },
        act: (cubit) => cubit.loadLocalePreference(),
        expect: () => [],
      );
    });
  });
}
