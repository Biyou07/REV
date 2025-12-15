import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Bloc/profile_state/profile_cubit.dart';
import '../../../../Bloc/profile_state/profile_state.dart';
import '../../../shared_widgets/custom_button.dart';
import '../../../shared_widgets/custom_text_field.dart';
import '../../../../generated/l10n/app_localizations.dart';

class ChangePasswordSection extends StatefulWidget {
  final bool isChangingPassword;
  final VoidCallback onStartChange;
  final VoidCallback onCancel;

  const ChangePasswordSection({
    required this.isChangingPassword,
    required this.onStartChange,
    required this.onCancel,
  });

  @override
  State<ChangePasswordSection> createState() => _ChangePasswordSectionState();
}

class _ChangePasswordSectionState extends State<ChangePasswordSection> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _passwordChangedSuccessfully = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        // Only show success snackbar when password is actually changed successfully
        if (_passwordChangedSuccessfully && !state.isChangingPassword) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.passwordChangedSuccessfully),
              backgroundColor: Color(0xFF2ECC71),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          );
          _currentPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();
          _passwordChangedSuccessfully = false;
        }
      },
      builder: (context, state) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final primaryColor = theme.colorScheme.primary;
        final hasError = state.currentPasswordError != null;

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.lock_outline,
                          color: primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppLocalizations.of(context)!.changePassword,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (!widget.isChangingPassword)
                    IconButton(
                      icon: Icon(Icons.edit, color: primaryColor),
                      onPressed: () {
                        _passwordChangedSuccessfully = false;
                        widget.onStartChange();
                      },
                    ),
                ],
              ),
              if (widget.isChangingPassword) ...[
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _currentPasswordController,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          // Clear error when user types
                          if (state.currentPasswordError != null) {
                            context.read<ProfileCubit>().clearError();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Current password is required';
                          }
                          if (state.currentPasswordError != null) {
                            return state.currentPasswordError;
                          }
                          return null;
                        },
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.currentPassword,
                          prefixIcon: Icon(Icons.lock_outline,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7)),
                          errorText: state.currentPasswordError,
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
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          // Clear error when user types
                          if (state.currentPasswordError != null) {
                            context.read<ProfileCubit>().clearError();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'New password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.confirmPassword,
                          prefixIcon: Icon(Icons.lock,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7)),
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
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onChanged: (value) {
                          // Clear error when user types
                          if (state.currentPasswordError != null) {
                            context.read<ProfileCubit>().clearError();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!
                                .pleaseConfirmPassword;
                          }
                          if (value != _newPasswordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.confirmNewPassword,
                          prefixIcon: Icon(Icons.lock_clock,
                              color:
                                  theme.colorScheme.onSurface.withOpacity(0.7)),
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
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              label: AppLocalizations.of(context)!.cancel,
                              onPressed: state.isLoading
                                  ? null
                                  : () {
                                      _currentPasswordController.clear();
                                      _newPasswordController.clear();
                                      _confirmPasswordController.clear();
                                      _passwordChangedSuccessfully = false;
                                      widget.onCancel();
                                    },
                              isPrimary: false,
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              label: state.isLoading
                                  ? AppLocalizations.of(context)!.changing
                                  : AppLocalizations.of(context)!.change,
                              onPressed: state.isLoading
                                  ? null
                                  : () async {
                                      if (_formKey.currentState!.validate()) {
                                        final success = await context
                                            .read<ProfileCubit>()
                                            .changePassword(
                                              currentPassword:
                                                  _currentPasswordController
                                                      .text,
                                              newPassword:
                                                  _newPasswordController.text,
                                              confirmPassword:
                                                  _confirmPasswordController
                                                      .text,
                                            );
                                        if (success) {
                                          _passwordChangedSuccessfully = true;
                                          _formKey.currentState!.reset();
                                        } else {
                                          // Trigger form validation to show error
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                            _formKey.currentState?.validate();
                                          });
                                        }
                                      }
                                    },
                              height: 48,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
