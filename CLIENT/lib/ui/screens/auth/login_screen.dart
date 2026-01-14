import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rev/data/repos/auth/user_repository_impl.dart';
import '../../shared_widgets/custom_button.dart';
import '../../../Bloc/auth_state/login_cubit.dart';
import '../../../Bloc/auth_state/login_state.dart';
import '../../../Bloc/prefrences_state/theme_cubit.dart';
import '../../../Bloc/prefrences_state/locale_cubit.dart';
import '../../../generated/l10n/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Inject UserRepositoryImpl which handles backend API calls
      create: (context) => LoginCubit(UserRepositoryImpl()),
      child: const _LoginScreenContent(),
    );
  }
}

class _LoginScreenContent extends StatefulWidget {
  const _LoginScreenContent();

  @override
  State<_LoginScreenContent> createState() => __LoginScreenContentState();
}

class __LoginScreenContentState extends State<_LoginScreenContent> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final double horiz = (size.width * 0.08).clamp(16, 28);
    final double spacing = (size.height * 0.02).clamp(12, 20);

    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        title: Text(AppLocalizations.of(context)!.logIn,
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
      body: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state.ok) {
            print('✅ Login successful, navigating to home...');
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              // Load user preferences after successful login
              await context.read<ThemeCubit>().loadThemePreference();
              await context.read<LocaleCubit>().loadLocalePreference();

              if (context.mounted) {
                print('🏠 Navigating to /home');
                Navigator.of(context).pushReplacementNamed('/home');
                context.read<LoginCubit>().resetSubmission();
              }
            });
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: Theme.of(context)
                    .inputDecorationTheme
                    .copyWith(
                      labelStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.85)),
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7)),
                      helperStyle: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                          fontSize: 11),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.14)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                            color: theme.colorScheme.primary, width: 1.6),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
              ),
              child: BlocBuilder<LoginCubit, LoginState>(
                builder: (context, state) {
                  final cubit = context.read<LoginCubit>();
                  final hasError = state.passwordError != null;

                  Future<void> _submit() async {
                    if (state.isSubmitting) return;
                    await cubit.submit();
                  }

                  return Form(
                    key: cubit.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: spacing * 2),
                        TextFormField(
                          style: TextStyle(color: theme.colorScheme.onSurface),
                          keyboardType: TextInputType.emailAddress,
                          validator: cubit.validateEmail,
                          textInputAction: TextInputAction.next,
                          onChanged: cubit.updateEmail,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.email,
                            prefixIcon:
                                const Icon(Icons.email_outlined, color: null),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE74C3C),
                                width: 1.6,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE74C3C),
                                width: 1.6,
                              ),
                            ),
                            enabledBorder: hasError
                                ? OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE74C3C),
                                      width: 1.6,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(height: spacing),
                        TextFormField(
                          style: TextStyle(color: theme.colorScheme.onSurface),
                          obscureText: _obscure,
                          validator: cubit.validatePassword,
                          textInputAction: TextInputAction.done,
                          onChanged: cubit.updatePassword,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.password,
                            prefixIcon: Icon(Icons.lock_outline,
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.7)),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(_obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                            ),
                            errorText: state.passwordError,
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE74C3C),
                                width: 1.6,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE74C3C),
                                width: 1.6,
                              ),
                            ),
                            enabledBorder: hasError
                                ? OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE74C3C),
                                      width: 1.6,
                                    ),
                                  )
                                : null,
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
                              ? AppLocalizations.of(context)!.signingIn
                              : AppLocalizations.of(context)!.signIn,
                          onPressed: state.isSubmitting ? null : _submit,
                          isPrimary: true,
                        ),
                        SizedBox(height: spacing),
                        Builder(
                          builder: (context) {
                            final innerTheme = Theme.of(context);
                            return CustomButton(
                              label:
                                  AppLocalizations.of(context)!.createAccount,
                              onPressed: () =>
                                  Navigator.of(context).pushNamed('/signup'),
                              isPrimary: false,
                              backgroundColor:
                                  innerTheme.colorScheme.surfaceVariant,
                              foregroundColor: innerTheme.colorScheme.onSurface,
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
