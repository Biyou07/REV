import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/custom_button.dart';
import '../../../../core/constants/constants.dart';
import '../../../Bloc/login_cubit.dart';
import '../../../Bloc/login_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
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
        title: Text('Log in', style: TextStyle(color: theme.colorScheme.onSurface)),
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
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushReplacementNamed('/home');
              context.read<LoginCubit>().resetSubmission();
            });
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horiz, vertical: spacing),
            child: BlocBuilder<LoginCubit, LoginState>(
                builder: (context, state) {
                  final cubit = context.read<LoginCubit>();
                  final theme = Theme.of(context);

                  Future<void> _submit() async {
                    if (state.isSubmitting) return;

                    final isValid = await cubit.submit();

                    if (!isValid && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Invalid email or password')),
                      );
                    }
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
                            labelText: 'Email',
                            labelStyle: TextStyle(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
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
                          obscureText: _obscure,
                          validator: cubit.validatePassword,
                          textInputAction: TextInputAction.done,
                          onChanged: cubit.updatePassword,
                          onFieldSubmitted: (_) => _submit(),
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
                          label: state.isSubmitting ? 'Signing in…' : 'Sign in',
                          onPressed: state.isSubmitting ? null : _submit,
                          isPrimary: true,
                        ),
                        SizedBox(height: spacing),
                        CustomButton(
                          label: 'Create an account',
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/signup'),
                          isPrimary: false,
                          backgroundColor: theme.colorScheme.surfaceVariant,
                          foregroundColor: theme.colorScheme.onSurface,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
    );
  }
}
