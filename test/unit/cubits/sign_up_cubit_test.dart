import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../../../lib/BLOC/auth/sign_up_cubit.dart';
import '../../../lib/BLOC/auth/sign_up_state.dart';
import '../../helpers/test_helpers.dart';

void main() {
  group('SignUpCubit', () {
    late SignUpCubit signUpCubit;
    late MockUserRepository mockUserRepository;
    late MockGlobalKey<FormState> mockFormKey;
    late MockFormState mockFormState;

    setUp(() {
      mockUserRepository = MockUserRepository();
      mockFormKey = MockGlobalKey<FormState>();
      mockFormState = MockFormState();
      signUpCubit = SignUpCubit(mockUserRepository, formKey: mockFormKey);

      // Default mocked behavior for form validation
      when(() => mockFormKey.currentState).thenReturn(mockFormState);
      when(() => mockFormState.validate()).thenReturn(true);
    });

    tearDown(() {
      signUpCubit.close();
    });

    test('initial state is correct', () {
      expect(signUpCubit.state, SignUpState.initial());
    });

    group('update methods', () {
      blocTest<SignUpCubit, SignUpState>(
        'updateEmail updates email in state',
        build: () => signUpCubit,
        act: (cubit) => cubit.updateEmail('test@test.com'),
        expect: () => [
          signUpCubit.state.copyWith({'email': 'test@test.com'})
        ],
      );

      blocTest<SignUpCubit, SignUpState>(
        'updateFirstName updates firstName',
        build: () => signUpCubit,
        act: (cubit) => cubit.updateFirstName('John'),
        expect: () => [
          signUpCubit.state.copyWith({'firstName': 'John'})
        ],
      );

      blocTest<SignUpCubit, SignUpState>(
        'updateLastName updates lastName',
        build: () => signUpCubit,
        act: (cubit) => cubit.updateLastName('Doe'),
        expect: () => [
          signUpCubit.state.copyWith({'lastName': 'Doe'})
        ],
      );

      blocTest<SignUpCubit, SignUpState>(
        'updateAgencyName updates agencyName',
        build: () => signUpCubit,
        act: (cubit) => cubit.updateAgencyName('My Agency'),
        expect: () => [
          signUpCubit.state.copyWith({'agencyName': 'My Agency'})
        ],
      );
    });

    group('validators', () {
      test('validateFirstName returns error if empty', () {
        expect(signUpCubit.validateFirstName(''), 'First name is required');
      });

      test('validateFirstName returns error if too short', () {
        expect(signUpCubit.validateFirstName('A'), 'Enter a valid first name');
      });

      test('validateFirstName returns error if contains numbers', () {
        expect(signUpCubit.validateFirstName('John123'), 'Only letters allowed');
      });

      test('validateFirstName returns null if valid', () {
        expect(signUpCubit.validateFirstName('John'), null);
      });

      test('validateEmail returns error if invalid', () {
        expect(signUpCubit.validateEmail('invalid'), 'Enter a valid email');
      });

      test('validatePassword returns error if too short', () {
        expect(signUpCubit.validatePassword('123'), 'Minimum 6 characters');
      });

      test('validateConfirmPassword returns error if does not match', () {
        signUpCubit.updatePassword('password123');
        expect(signUpCubit.validateConfirmPassword('wrong'), 'Passwords do not match');
      });
    });

    group('submit', () {
      blocTest<SignUpCubit, SignUpState>(
        'successful signup updates state correctly',
        build: () {
          when(() => mockUserRepository.signup(
                firstName: any(named: 'firstName'),
                lastName: any(named: 'lastName'),
                email: any(named: 'email'),
                password: any(named: 'password'),
                agencyName: any(named: 'agencyName'),
                phone: any(named: 'phone'),
                address: any(named: 'address'),
              )).thenAnswer((_) async => 'user-id-123');
          return signUpCubit;
        },
        act: (cubit) async {
          cubit.updateFirstName('John');
          cubit.updateLastName('Doe');
          cubit.updateEmail('test@test.com');
          cubit.updateAgencyName('My Agency');
          cubit.updatePassword('password123');
          cubit.updateConfirmPassword('password123');
          await cubit.submit();
        },
        skip: 6, // Skip updates, focus on submit
        expect: () => [
          signUpCubit.state.copyWith({
            'firstName': 'John',
            'lastName': 'Doe',
            'email': 'test@test.com',
            'agencyName': 'My Agency',
            'password': 'password123',
            'confirmPassword': 'password123',
            'isSubmitting': true,
          }),
          signUpCubit.state.copyWith({
            'firstName': 'John',
            'lastName': 'Doe',
            'email': 'test@test.com',
            'agencyName': 'My Agency',
            'password': 'password123',
            'confirmPassword': 'password123',
            'isSubmitting': false,
            'ok': true,
          }),
        ],
      );

      blocTest<SignUpCubit, SignUpState>(
        'failed signup updates state with error',
        build: () {
          when(() => mockUserRepository.signup(
                firstName: any(named: 'firstName'),
                lastName: any(named: 'lastName'),
                email: any(named: 'email'),
                password: any(named: 'password'),
                agencyName: any(named: 'agencyName'),
                phone: any(named: 'phone'),
                address: any(named: 'address'),
              )).thenThrow(Exception('Signup failed'));
          return signUpCubit;
        },
        act: (cubit) async {
          cubit.updateFirstName('John');
          cubit.updateLastName('Doe');
          cubit.updateEmail('test@test.com');
          cubit.updateAgencyName('My Agency');
          cubit.updatePassword('password123');
          cubit.updateConfirmPassword('password123');
          await cubit.submit();
        },
        skip: 6,
        expect: () => [
          signUpCubit.state.copyWith({
            'firstName': 'John',
            'lastName': 'Doe',
            'email': 'test@test.com',
            'agencyName': 'My Agency',
            'password': 'password123',
            'confirmPassword': 'password123',
            'isSubmitting': true,
          }),
          signUpCubit.state.copyWith({
            'firstName': 'John',
            'lastName': 'Doe',
            'email': 'test@test.com',
            'agencyName': 'My Agency',
            'password': 'password123',
            'confirmPassword': 'password123',
            'isSubmitting': false,
            'errorMessage': 'Exception: Signup failed',
          }),
        ],
      );
    });
  });
}
