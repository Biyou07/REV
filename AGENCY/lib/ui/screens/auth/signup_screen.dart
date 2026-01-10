import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repos/auth/user_repository_impl.dart';
import '../../../shared_widgets/custom_button.dart';
import '../../../BLOC/auth/sign_up_cubit.dart';
import '../../../BLOC/auth/sign_up_state.dart';
import '../../../core/constants.dart';
import 'package:rev/generated/l10n/app_localizations.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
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
          print('✅ Agency signup successful, navigating to home...');
          WidgetsBinding.instance.addPostFrameCallback((_) async {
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
          print('🔵 BUTTON PRESSED: Create Account');
          if (state.isSubmitting) {
            print('⚠️ Already submitting, ignoring');
            return;
          }
          print('▶️ Calling cubit.submit()');
          await cubit.submit();
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            title: Text(
              AppLocalizations.of(context)!.signUp,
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
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horiz,
                vertical: spacing,
              ),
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
                child: Form(
                  key: cubit.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: spacing * 2),
                      // First Name
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: cubit.validateFirstName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateFirstName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.firstName,
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Last Name
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: cubit.validateLastName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateLastName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.lastName,
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Email
                      BlocBuilder<SignUpCubit, SignUpState>(
                        builder: (context, state) {
                          return TextFormField(
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: cubit.validateEmail,
                            textInputAction: TextInputAction.next,
                            onChanged: cubit.updateEmail,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.email,
                              helperText: AppLocalizations.of(
                                context,
                              )!.emailHelper,
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                color: AppColors.textPrimary,
                              ),
                              errorText: state.emailError,
                            ),
                          );
                        },
                      ),
                      SizedBox(height: spacing),
                      // Agency Name
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: cubit.validateAgencyName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateAgencyName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.agencyName,
                          hintText: AppLocalizations.of(
                            context,
                          )!.agencyNameHint,
                          helperText: AppLocalizations.of(
                            context,
                          )!.agencyNameHelper,
                          prefixIcon: Icon(
                            Icons.business_outlined,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Phone Number
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        keyboardType: TextInputType.phone,
                        validator: cubit.validatePhone,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updatePhone,
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          helperText: 'Optional',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Address
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        validator: cubit.validateAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateAddress,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Address',
                          helperText: 'Optional - Agency address',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Password
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        obscureText: _obscure,
                        validator: cubit.validatePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updatePassword,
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
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Confirm Password
                      TextFormField(
                        style: const TextStyle(color: AppColors.textPrimary),
                        obscureText: _obscureConfirm,
                        validator: cubit.validateConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onChanged: cubit.updateConfirmPassword,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          )!.confirmPassword,
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: AppColors.textPrimary,
                            ),
                          ),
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
