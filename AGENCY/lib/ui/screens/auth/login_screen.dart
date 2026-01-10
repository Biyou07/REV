import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repos/auth/user_repository_impl.dart';
import '../../../shared_widgets/custom_button.dart';
import '../../../BLOC/auth/login_cubit.dart';
import '../../../BLOC/auth/login_state.dart';
import '../../../core/constants.dart';
import 'package:rev/generated/l10n/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          AppLocalizations.of(context)!.logIn,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.textPrimary.withValues(alpha: 0.12),
          ),
        ),
      ),
      body: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state.ok) {
            print('✅ Agency login successful, navigating to home...');
            WidgetsBinding.instance.addPostFrameCallback((_) async {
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
                inputDecorationTheme: InputDecorationTheme(
                  filled: true,
                  fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
                  labelStyle: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  hintStyle: TextStyle(
                    color: AppColors.textPrimary.withOpacity(0.7),
                    fontSize: 14,
                  ),
                  helperStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: AppColors.textPrimary.withValues(alpha: 0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 1.6,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 1.6,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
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
                          style: const TextStyle(color: AppColors.textPrimary),
                          keyboardType: TextInputType.emailAddress,
                          validator: cubit.validateEmail,
                          textInputAction: TextInputAction.next,
                          onChanged: cubit.updateEmail,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.email,
                            prefixIcon: const Icon(
                              Icons.email_outlined,
                              color: AppColors.textPrimary,
                            ),
                            enabledBorder: hasError
                                ? OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: AppColors.error,
                                      width: 1.6,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(height: spacing),
                        TextFormField(
                          style: const TextStyle(color: AppColors.textPrimary),
                          obscureText: _obscure,
                          validator: cubit.validatePassword,
                          textInputAction: TextInputAction.done,
                          onChanged: cubit.updatePassword,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.password,
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: AppColors.textPrimary.withOpacity(0.7),
                            ),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            errorText: state.passwordError,
                            enabledBorder: hasError
                                ? OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: AppColors.error,
                                      width: 1.6,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(height: spacing * 1.5),
                        Center(
                          child: Icon(
                            Icons.car_rental,
                            size: 80,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: spacing * 1.5),
                        CustomButton(
                          label: state.isSubmitting
                              ? AppLocalizations.of(context)!.signingIn
                              : AppLocalizations.of(context)!.logIn,
                          onPressed: state.isSubmitting ? null : _submit,
                          isPrimary: true,
                        ),
                        SizedBox(height: spacing),
                        CustomButton(
                          label: AppLocalizations.of(context)!.createAccount,
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/signup'),
                          isPrimary: false,
                          backgroundColor: AppColors.surfaceVariant,
                          foregroundColor: AppColors.textPrimary,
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
