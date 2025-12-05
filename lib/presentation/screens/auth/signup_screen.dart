import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/custom_button.dart';
import '../../../../core/constants/constants.dart';
import '../../../Bloc/sign_up_cubit.dart';
import '../../../Bloc/sign_up_state.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignUpCubit(),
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
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacementNamed('/home');
            context.read<SignUpCubit>().resetSubmission();
          });
        }
      },
      builder: (context, state) {
        final cubit = context.read<SignUpCubit>();

        Future<void> _submit() async {
          if (state.isSubmitting) return;
          await cubit.submit();
        }

        final theme = Theme.of(context);
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: theme.colorScheme.onSurface,
            title: Text('Sign Up', style: TextStyle(color: theme.colorScheme.onSurface)),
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
                  inputDecorationTheme: InputDecorationTheme(
                    labelStyle:
                        TextStyle(color: Colors.white.withOpacity(0.85)),
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                    helperStyle: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.18),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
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
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.emailAddress,
                        validator: cubit.validateEmail,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateEmail,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          helperText: 'Enter your email address',
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: const TextStyle(color: Colors.white),
                        validator: cubit.validateName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateName,
                        decoration: const InputDecoration(
                          labelText: 'First name',
                          helperText:
                              "Enter your first name as it appears in your driver's licence",
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: const TextStyle(color: Colors.white),
                        validator: cubit.validateLastName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateLastName,
                        decoration: const InputDecoration(
                          labelText: 'Last name',
                          helperText:
                              "Enter your last name as it appears in your driver's licence",
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.phone,
                        validator: cubit.validatePhoneNumber,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updatePhoneNumber,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          helperText: 'Enter your phone number',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: const TextStyle(color: Colors.white),
                        validator: cubit.validateLicenseNumber,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateLicenseNumber,
                        decoration: const InputDecoration(
                          labelText: 'License number',
                          helperText:
                              "Enter your driver's license number",
                          prefixIcon: Icon(
                            Icons.credit_card_outlined,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: const TextStyle(color: Colors.white),
                        obscureText: _obscure,
                        validator: cubit.validatePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          cubit.updatePassword(value);
                          cubit.updateValidatedPassword(value);
                        },
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.white70,
                          ),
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
                        style: const TextStyle(color: Colors.white),
                        obscureText: _obscureConfirm,
                        validator: cubit.validateConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onChanged: cubit.updateConfirmPassword,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Colors.white70,
                          ),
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
                      SizedBox(height: spacing * 1.5),
                      Center(
                        child: Image.asset(
                          'lib/assets/images/volvo_logo.png',
                          width: (size.width * 0.28).clamp(90, 120),
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: spacing * 1.5),
                      CustomButton(
                        label:
                            state.isSubmitting ? 'Creating…' : 'Create account',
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
