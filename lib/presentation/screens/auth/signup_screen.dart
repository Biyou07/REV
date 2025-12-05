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
              child: Form(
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
                          labelText: 'Email',
<<<<<<< HEAD
                          labelStyle: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          helperText:
                              "Enter your first name as it appears in your driver's licence",
                          helperStyle: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
=======
                          helperText: 'Enter your email address',
>>>>>>> 76ea8cc08499b354229f2ae212c5b634f1e084e2
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.primary,
                              width: 1.6,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        validator: cubit.validateName,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.updateName,
                        decoration: InputDecoration(
                          labelText: 'First name',
                          labelStyle: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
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
                          helperStyle: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.primary,
                              width: 1.6,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing),
                      TextFormField(
<<<<<<< HEAD
                        style: TextStyle(color: theme.colorScheme.onSurface),
=======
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
>>>>>>> 76ea8cc08499b354229f2ae212c5b634f1e084e2
                        obscureText: _obscure,
                        validator: cubit.validatePassword,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          cubit.updatePassword(value);
                          cubit.updateValidatedPassword(value);
                        },
                        decoration: InputDecoration(
                          labelText: 'Password',
                          labelStyle: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.primary,
                              width: 1.6,
                            ),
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
                          labelText: 'Confirm password',
                          labelStyle: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.primary,
                              width: 1.6,
                            ),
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
        );
      },
    );
  }
}
