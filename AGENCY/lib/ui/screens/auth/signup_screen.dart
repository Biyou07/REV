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
          backgroundColor: Theme.of(context).colorScheme.background,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
            title: Text(
              AppLocalizations.of(context)!.signUp,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            centerTitle: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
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
                    fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                    ),
                    hintStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      fontSize: 14,
                    ),
                    helperStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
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
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        validator: cubit.validateFirstName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateFirstName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.firstName,
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Last Name
                      TextFormField(
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        validator: cubit.validateLastName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateLastName,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.lastName,
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Email
                      BlocBuilder<SignUpCubit, SignUpState>(
                        builder: (context, state) {
                          return TextFormField(
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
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
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              errorText: state.emailError,
                            ),
                          );
                        },
                      ),
                      SizedBox(height: spacing),
                      // Agency Name
                      TextFormField(
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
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
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Phone Number
                      TextFormField(
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        keyboardType: TextInputType.phone,
                        validator: cubit.validatePhone,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updatePhone,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.phone,
                          helperText: AppLocalizations.of(context)!.optional,
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Address
                      TextFormField(
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        validator: cubit.validateAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateAddress,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.address,
                          helperText: '${AppLocalizations.of(context)!.optional} - ${AppLocalizations.of(context)!.agencyAddress}',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Password
                      TextFormField(
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        obscureText: _obscure,
                        validator: cubit.validatePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updatePassword,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.password,
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      // Confirm Password
                      TextFormField(
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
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
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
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
                            activeColor: AppColors.primary,
                          ),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)!.rememberMe,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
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
