import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rev/data/repos/auth/user_repository_impl.dart';
import '../../shared_widgets/custom_button.dart';
import '../../../Bloc/auth_state/sign_up_cubit.dart';
import '../../../Bloc/auth_state/sign_up_state.dart';
import '../../../Bloc/prefrences_state/theme_cubit.dart';
import '../../../Bloc/prefrences_state/locale_cubit.dart';
import '../../../generated/l10n/app_localizations.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Inject UserRepositoryImpl which handles backend API calls
      create: (context) => SignUpCubit(UserRepositoryImpl()),
      child: const _SignUpScreenContent(),
    );
  }
}

class _SignUpScreenContent extends StatefulWidget {
  const _SignUpScreenContent();

  @override
  State<_SignUpScreenContent> createState() => __SignUpScreenContentState();
}

class __SignUpScreenContentState extends State<_SignUpScreenContent> {
  bool _obscure = true;
  bool _obscureConfirm = true;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);

    return BlocConsumer<SignUpCubit, SignUpState>(
      listener: (context, state) {
        if (state.ok) {
          print('✅ Signup successful, navigating to home...');
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            // Load user preferences after successful signup
            await context.read<ThemeCubit>().loadThemePreference();
            await context.read<LocaleCubit>().loadLocalePreference();

            if (context.mounted) {
              print('🏠 Navigating to /home');
              Navigator.of(context).pushReplacementNamed('/home');
              context.read<SignUpCubit>().resetSubmission();
            }
          });
        }
      },
      builder: (context, state) {
        final cubit = context.read<SignUpCubit>();

        Future<void> _submit() async {
          print('\ud83d\udd35 BUTTON PRESSED: Create Account');
          if (state.isSubmitting) {
            print('\u26a0\ufe0f Already submitting, ignoring');
            return;
          }
          print('\u25b6\ufe0f Calling cubit.submit()');
          await cubit.submit();
        }

        final theme = Theme.of(context);
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: theme.colorScheme.onSurface,
            title: Text(AppLocalizations.of(context)!.signUp,
                style: TextStyle(color: theme.colorScheme.onSurface)),
            centerTitle: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding:
                  EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
              child: Theme(
                data: Theme.of(context).copyWith(
                  inputDecorationTheme: Theme.of(context)
                      .inputDecorationTheme
                      .copyWith(
                        labelStyle: theme.textTheme.bodyMedium?.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.85)),
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.7)),
                        helperStyle: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                            fontSize: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.18),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: theme.colorScheme.primary,
                            width: 1.6,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                ),
                child: Form(
                  key: cubit.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: spacing * 2),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        validator: cubit.validateFirstName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateFirstName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.firstName,
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        validator: cubit.validateLastName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateLastName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.lastName,
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      SizedBox(height: spacing),
                      BlocBuilder<SignUpCubit, SignUpState>(
                        builder: (context, state) {
                          return TextFormField(
                            style:
                                TextStyle(color: theme.colorScheme.onSurface),
                            keyboardType: TextInputType.emailAddress,
                            validator: cubit.validateEmail,
                            textInputAction: TextInputAction.next,
                            onChanged: cubit.updateEmail,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.email,
                              prefixIcon: const Icon(Icons.email_outlined),
                              errorText: state.emailError,
                            ),
                          );
                        },
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        keyboardType: TextInputType.phone,
                        validator: cubit.validatePhone,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updatePhone,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.phone,
                          helperText: AppLocalizations.of(context)!.optional,
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      SizedBox(height: spacing),
                      BlocBuilder<SignUpCubit, SignUpState>(
                        builder: (context, state) {
                          return TextFormField(
                            style:
                                TextStyle(color: theme.colorScheme.onSurface),
                            validator: cubit.validateLicenseNumber,
                            textInputAction: TextInputAction.next,
                            onChanged: cubit.updateLicenseNumber,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.license,
                              helperText: AppLocalizations.of(context)!.optional,
                              prefixIcon: const Icon(Icons.badge_outlined),
                              errorText: state.licenseError,
                            ),
                          );
                        },
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        obscureText: _obscure,
                        validator: cubit.validatePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          cubit.updatePassword(value);
                        },
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.password,
                          prefixIcon: Icon(Icons.lock_outline,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7)),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure
                                ? Icons.visibility_off
                                : Icons.visibility),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        obscureText: _obscureConfirm,
                        validator: cubit.validateConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onChanged: cubit.updateConfirmPassword,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.confirmPassword,
                          prefixIcon: Icon(Icons.lock_outline,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7)),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(_obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Remember Me Checkbox
                      Row(
                        children: [
                          Checkbox(
                            value: state.rememberMe,
                            onChanged: (value) {
                              cubit.updateRememberMe(value ?? false);
                            },
                            activeColor: theme.colorScheme.primary,
                          ),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)!.rememberMe,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: spacing * 1.5),
                      Center(
                        child: Image.asset(
                          'lib/assets/images/rev_logo.png',
                          width: (size.width * 0.28).clamp(90, 160),
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: spacing * 1.5),
                      CustomButton(
                        label: state.isSubmitting
                            ? AppLocalizations.of(context)!.creatingAccount
                            : AppLocalizations.of(context)!.createAccount,
                        onPressed: state.isSubmitting ? null : _submit,
                        isPrimary: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
