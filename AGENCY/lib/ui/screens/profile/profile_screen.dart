import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../BLOC/preferences/locale_cubit.dart';
import '../../../BLOC/preferences/locale_state.dart';
import '../../../BLOC/preferences/theme_cubit.dart';
import '../../../BLOC/preferences/theme_state.dart';
import '../../../BLOC/profile/profile_cubit.dart';
import '../../../BLOC/profile/profile_state.dart';
import '../../../entities/agency_profile.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../routes/app_routes.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../shared_widgets/custom_button.dart';
import '../../../shared_widgets/custom_text_field.dart';
import '../profile/widgets/language_section.dart';
import '../profile/widgets/theme_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _agencyNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final TextEditingController _currentPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileCubit>().loadProfile();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _agencyNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.profile,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.error != null && state.currentPasswordError == null) {
            // General error (like profile update success/failure)
            final isSuccess =
                state.error?.contains('success') == true ||
                state.passwordData['success'] == true;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: isSuccess
                    ? const Color(0xFF2ECC71)
                    : theme.colorScheme.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          final profile = state.profile;

          if (state.isLoading && profile == null) {
            return Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            );
          }

          if (profile == null) {
            return Center(
              child: Text(
                AppLocalizations.of(context)!.noDataAvailable,
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            );
          }

          if (!state.isEditing) {
            _firstNameController.text = profile.firstName;
            _lastNameController.text = profile.lastName;
            _agencyNameController.text = profile.agencyName;
            _emailController.text = profile.email;
            _phoneController.text = profile.phone;
            _addressController.text = profile.address;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                _InfoSection(
                  isEditing: state.isEditing,
                  firstNameController: _firstNameController,
                  lastNameController: _lastNameController,
                  agencyNameController: _agencyNameController,
                  emailController: _emailController,
                  phoneController: _phoneController,
                  addressController: _addressController,
                  profile: profile,
                  onEdit: () => context.read<ProfileCubit>().startEditing(),
                  onCancel: () => context.read<ProfileCubit>().cancelEditing(),
                  onSave: () => context.read<ProfileCubit>().updateProfile(
                    firstName: _firstNameController.text.trim(),
                    lastName: _lastNameController.text.trim(),
                    agencyName: _agencyNameController.text.trim(),
                    email: _emailController.text.trim(),
                    phone: _phoneController.text.trim(),
                    address: _addressController.text.trim(),
                  ),
                ),
                const SizedBox(height: 20),

                _StatsSection(
                  rating: profile.averageRating,
                  reviews: profile.reviewsCount,
                ),
                const SizedBox(height: 20),

                _ChangePasswordSection(
                  isChangingPassword: state.isChangingPassword,
                  onStart: () =>
                      context.read<ProfileCubit>().startChangingPassword(),
                  onCancel: () =>
                      context.read<ProfileCubit>().cancelChangingPassword(),
                  onSubmit: (current, newPwd, confirm) =>
                      context.read<ProfileCubit>().changePassword(
                        currentPassword: current,
                        newPassword: newPwd,
                        confirmPassword: confirm,
                      ),
                ),
                const SizedBox(height: 16),

                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return ThemeSection(
                      currentTheme: themeState.themeMode,
                      onThemeChanged: (mode) {
                        context.read<ThemeCubit>().setThemeMode(mode);
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                BlocBuilder<LocaleCubit, LocaleState>(
                  builder: (context, localeState) {
                    return LanguageSection(
                      currentLocale: localeState.locale,
                      onLanguageChanged: (locale) {
                        context.read<LocaleCubit>().setLocale(locale);
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: CustomButton(
                    label: AppLocalizations.of(context)!.logOut,
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                    onPressed: () => _showLogoutDialog(context),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppLocalizations.of(context)!.logOutTitle,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.logOutConfirmation,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 16,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.welcome, (route) => false);
            },
            child: Text(
              AppLocalizations.of(context)!.logOut,
              style: TextStyle(
                color: theme.colorScheme.error,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.isEditing,
    required this.firstNameController,
    required this.lastNameController,
    required this.agencyNameController,
    required this.emailController,
    required this.phoneController,
    required this.addressController,
    required this.profile,
    required this.onEdit,
    required this.onCancel,
    required this.onSave,
  });

  final bool isEditing;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController agencyNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final AgencyProfile profile;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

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
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: primaryColor,
            child: Text(
              profile.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (isEditing) ...[
            CustomTextField(
              controller: firstNameController,
              label: AppLocalizations.of(context)!.firstName,
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: lastNameController,
              label: AppLocalizations.of(context)!.lastName,
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: agencyNameController,
              label: AppLocalizations.of(context)!.agencyName,
              prefixIcon: Icons.business,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: emailController,
              label: AppLocalizations.of(context)!.email,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: phoneController,
              label: AppLocalizations.of(context)!.phone,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: addressController,
              label: AppLocalizations.of(context)!.address,
              prefixIcon: Icons.location_on_outlined,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: AppLocalizations.of(context)!.cancel,
                    onPressed: () {
                      firstNameController.text = profile.firstName;
                      lastNameController.text = profile.lastName;
                      agencyNameController.text = profile.agencyName;
                      emailController.text = profile.email;
                      phoneController.text = profile.phone;
                      addressController.text = profile.address;
                      onCancel();
                    },
                    isPrimary: false,
                    height: 48,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: AppLocalizations.of(context)!.save,
                    onPressed: onSave,
                    height: 48,
                  ),
                ),
              ],
            ),
          ] else ...[
            Text(
              profile.fullName,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              profile.email,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Divider(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              height: 32,
            ),
            _InfoRow(
              icon: Icons.person_outline,
              label: AppLocalizations.of(context)!.firstName,
              value: profile.firstName,
            ),
            const SizedBox(height: 20),
            _InfoRow(
              icon: Icons.person_outline,
              label: AppLocalizations.of(context)!.lastName,
              value: profile.lastName,
            ),
            const SizedBox(height: 20),
            _InfoRow(
              icon: Icons.business_outlined,
              label: AppLocalizations.of(context)!.agencyName,
              value: profile.agencyName,
            ),
            const SizedBox(height: 20),
            _InfoRow(
              icon: Icons.phone_outlined,
              label: AppLocalizations.of(context)!.phone,
              value: profile.phone,
            ),
            const SizedBox(height: 20),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: AppLocalizations.of(context)!.address,
              value: profile.address,
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: AppLocalizations.of(context)!.editProfile,
              onPressed: onEdit,
              isPrimary: false,
              height: 48,
              icon: const Icon(Icons.edit),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryColor, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.rating, required this.reviews});

  final double rating;
  final int reviews;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7A3BE6).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  color: Color(0xFF7A3BE6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                AppLocalizations.of(context)!.statistics,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: AppLocalizations.of(context)!.averageRating,
                  value: rating.toStringAsFixed(1),
                  icon: Icons.star,
                  color: const Color(0xFFFFA500),
                  subtitle: AppLocalizations.of(context)!.reviews,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: AppLocalizations.of(context)!.reviews,
                  value: reviews.toString(),
                  icon: Icons.rate_review,
                  color: const Color(0xFF2ECC71),
                  subtitle: AppLocalizations.of(context)!.reviews,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordSection extends StatefulWidget {
  const _ChangePasswordSection({
    required this.isChangingPassword,
    required this.onStart,
    required this.onCancel,
    required this.onSubmit,
  });

  final bool isChangingPassword;
  final VoidCallback onStart;
  final VoidCallback onCancel;
  final Future<bool> Function(String, String, String) onSubmit;

  @override
  State<_ChangePasswordSection> createState() => _ChangePasswordSectionState();
}

class _ChangePasswordSectionState extends State<_ChangePasswordSection> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        // Show success snackbar when password is changed successfully
        if (state.passwordData['success'] == true &&
            !state.isChangingPassword) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.passwordChangedSuccess),
              backgroundColor: const Color(0xFF2ECC71),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          _currentPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();
        }
      },
      builder: (context, state) {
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
                      onPressed: widget.onStart,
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
                          if (state.currentPasswordError != null) {
                            context.read<ProfileCubit>().clearError();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.fieldRequired;
                          }
                          if (state.currentPasswordError != null) {
                            return state.currentPasswordError;
                          }
                          return null;
                        },
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText: l10n.currentPassword,
                          hintText: l10n.enterCurrentPassword,
                          prefixIcon: Icon(
                            Icons.lock_outline,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          errorText: state.currentPasswordError,
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.error,
                              width: 1.6,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: theme.colorScheme.error,
                              width: 1.6,
                            ),
                          ),
                          enabledBorder: hasError
                              ? OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: theme.colorScheme.error,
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
                          if (state.currentPasswordError != null) {
                            context.read<ProfileCubit>().clearError();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.fieldRequired;
                          }
                          if (value.length < 6) {
                            return l10n.passwordMinLength;
                          }
                          return null;
                        },
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText: l10n.newPassword,
                          hintText: l10n.enterNewPassword,
                          prefixIcon: Icon(
                            Icons.lock,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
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
                          if (state.currentPasswordError != null) {
                            context.read<ProfileCubit>().clearError();
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.fieldRequired;
                          }
                          if (value != _newPasswordController.text) {
                            return l10n.passwordsDoNotMatch;
                          }
                          return null;
                        },
                        style: TextStyle(color: theme.colorScheme.onSurface),
                        decoration: InputDecoration(
                          labelText: l10n.confirmNewPassword,
                          hintText: l10n.reenterNewPassword,
                          prefixIcon: Icon(
                            Icons.lock,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              label: AppLocalizations.of(context)!.cancel,
                              onPressed: () {
                                _currentPasswordController.clear();
                                _newPasswordController.clear();
                                _confirmPasswordController.clear();
                                widget.onCancel();
                              },
                              isPrimary: false,
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              label: AppLocalizations.of(context)!.save,
                              onPressed: () async {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  final success = await widget.onSubmit(
                                    _currentPasswordController.text,
                                    _newPasswordController.text,
                                    _confirmPasswordController.text,
                                  );
                                  if (success && mounted) {
                                    _currentPasswordController.clear();
                                    _newPasswordController.clear();
                                    _confirmPasswordController.clear();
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
