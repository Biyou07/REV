import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../lib/services/preferences_service.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('PreferencesService', () {
    late PreferencesService preferencesService;
    late MockSharedPreferences mockSharedPreferences;

    setUp(() {
      mockSharedPreferences = MockSharedPreferences();
      preferencesService = PreferencesService();
    });

    group('loadPreferences', () {
      test('returns theme and language when both are saved', () async {
        SharedPreferences.setMockInitialValues({
          'theme': 'dark',
          'language': 'fr',
        });

        final result = await preferencesService.loadPreferences();

        expect(result, {
          'theme': 'dark',
          'language': 'fr',
        });
      });

      test('returns only theme when language is not saved', () async {
        SharedPreferences.setMockInitialValues({
          'theme': 'light',
        });

        final result = await preferencesService.loadPreferences();

        expect(result, {'theme': 'light'});
      });

      test('returns null when no preferences are saved', () async {
        SharedPreferences.setMockInitialValues({});

        final result = await preferencesService.loadPreferences();

        expect(result, null);
      });
    });

    group('saveTheme', () {
      test('saves theme preference', () async {
        SharedPreferences.setMockInitialValues({});

        await preferencesService.saveTheme('dark');

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('theme'), 'dark');
      });
    });

    group('saveLanguage', () {
      test('saves language preference', () async {
        SharedPreferences.setMockInitialValues({});

        await preferencesService.saveLanguage('ar');

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('language'), 'ar');
      });
    });
  });
}
