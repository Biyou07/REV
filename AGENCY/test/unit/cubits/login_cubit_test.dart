import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../lib/BLOC/auth/login_cubit.dart';
import '../../../lib/BLOC/auth/login_state.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('LoginCubit', () {
    late LoginCubit loginCubit;
    late MockUserRepository mockUserRepository;
    late MockGlobalKey<FormState> mockFormKey;
    late MockFormState mockFormState;

    setUp(() {
      mockUserRepository = MockUserRepository();
      mockFormKey = MockGlobalKey<FormState>();
      mockFormState = MockFormState();
      loginCubit = LoginCubit(mockUserRepository, formKey: mockFormKey);

      // Default mocked behavior for form validation
      when(() => mockFormKey.currentState).thenReturn(mockFormState);
      when(() => mockFormState.validate()).thenReturn(true);
    });

    tearDown(() {
      loginCubit.close();
    });

    test('initial state is correct', () {
      expect(
        loginCubit.state,
        LoginState.initial(),
      );
    });

    group('updateEmail', () {
      blocTest<LoginCubit, LoginState>(
        'updates email in state',
        build: () => loginCubit,
        act: (cubit) => cubit.updateEmail('test@example.com'),
        expect: () => [
          const LoginState(
            email: 'test@example.com',
            password: '',
            isSubmitting: false,
            ok: false,
          ),
        ],
      );
    });

    group('updatePassword', () {
      blocTest<LoginCubit, LoginState>(
        'updates password in state',
        build: () => loginCubit,
        act: (cubit) => cubit.updatePassword('password123'),
        expect: () => [
          const LoginState(
            email: '',
            password: 'password123',
            isSubmitting: false,
            ok: false,
          ),
        ],
      );
    });

    group('submit', () {
      blocTest<LoginCubit, LoginState>(
        'successful login sets ok to true',
        build: () {
          when(() => mockUserRepository.login(
                email: any(named: 'email'),
                password: any(named: 'password'),
              )).thenAnswer((_) async => 'user-id-123');
          return loginCubit;
        },
        seed: () => const LoginState(
          email: 'test@example.com',
          password: 'password123',
          isSubmitting: false,
          ok: false,
        ),
        act: (cubit) => cubit.submit(),
        expect: () => [
          const LoginState(
            email: 'test@example.com',
            password: 'password123',
            isSubmitting: true,
            ok: false,
          ),
          const LoginState(
            email: 'test@example.com',
            password: 'password123',
            isSubmitting: false,
            ok: true,
          ),
        ],
        verify: (_) {
          verify(() => mockUserRepository.login(
                email: 'test@example.com',
                password: 'password123',
              )).called(1);
        },
      );

      blocTest<LoginCubit, LoginState>(
        'failed login shows error',
        build: () {
          when(() => mockUserRepository.login(
                email: any(named: 'email'),
                password: any(named: 'password'),
              )).thenThrow(Exception('Invalid credentials'));
          return loginCubit;
        },
        seed: () => const LoginState(
          email: 'test@example.com',
          password: 'wrongpassword',
          isSubmitting: false,
          ok: false,
        ),
        act: (cubit) => cubit.submit(),
        expect: () => [
          const LoginState(
            email: 'test@example.com',
            password: 'wrongpassword',
            isSubmitting: true,
            ok: false,
          ),
          const LoginState(
            email: 'test@example.com',
            password: 'wrongpassword',
            isSubmitting: false,
            ok: false,
            errorMessage: 'Exception: Invalid credentials',
            passwordError: 'Invalid email or password',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'returns early if form validation fails',
        build: () {
          when(() => mockFormState.validate()).thenReturn(false);
          return loginCubit;
        },
        seed: () => const LoginState(
          email: 'test@example.com',
          password: 'password123',
          isSubmitting: false,
          ok: false,
        ),
        act: (cubit) => cubit.submit(),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockUserRepository.login(
                email: any(named: 'email'),
                password: any(named: 'password'),
              ));
        },
      );
    });

    group('validateEmail', () {
      test('returns error for empty email', () {
        final result = loginCubit.validateEmail('');
        expect(result, 'Email is required');
      });

      test('returns error for invalid email format', () {
        final result = loginCubit.validateEmail('invalid-email');
        expect(result, 'Enter a valid email');
      });

      test('returns null for valid email', () {
        final result = loginCubit.validateEmail('test@example.com');
        expect(result, null);
      });
    });

    group('validatePassword', () {
      test('returns error for empty password', () {
        final result = loginCubit.validatePassword('');
        expect(result, 'Password is required');
      });

      test('returns null for valid password', () {
        final result = loginCubit.validatePassword('password123');
        expect(result, null);
      });
    });

    group('resetSubmission', () {
      blocTest<LoginCubit, LoginState>(
        'resets ok flag',
        build: () => loginCubit,
        seed: () => const LoginState(
          email: 'test@example.com',
          password: 'password123',
          isSubmitting: false,
          ok: true,
        ),
        act: (cubit) => cubit.resetSubmission(),
        expect: () => [
          const LoginState(
            email: 'test@example.com',
            password: 'password123',
            isSubmitting: false,
            ok: false,
          ),
        ],
      );
    });
  });
}
