import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/models/user_model.dart';
import '../../../../Bloc/profile_state/profile_cubit.dart';
import '../../../shared_widgets/custom_button.dart';
import '../../../shared_widgets/custom_text_field.dart';
import '../../../../generated/l10n/app_localizations.dart';

class UserInfoSection extends StatefulWidget {
  final UserModel user;
  final bool isEditing;
  final VoidCallback onEdit;
  final Function(String) onSave;
  final VoidCallback onCancel;

  const UserInfoSection({
    required this.user,
    required this.isEditing,
    required this.onEdit,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<UserInfoSection> createState() => _UserInfoSectionState();
}

class _UserInfoSectionState extends State<UserInfoSection> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _licenseController;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.user.firstName);
    _lastNameController = TextEditingController(text: widget.user.lastName);
    _phoneController = TextEditingController(text: widget.user.phone ?? '');
    _licenseController =
        TextEditingController(text: widget.user.licenseNumber ?? '');
  }

  @override
  void didUpdateWidget(UserInfoSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user && !widget.isEditing) {
      _firstNameController.text = widget.user.firstName;
      _lastNameController.text = widget.user.lastName;
      _phoneController.text = widget.user.phone ?? '';
      _licenseController.text = widget.user.licenseNumber ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_firstNameController.text.trim().isEmpty ||
        _lastNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('First and last name are required'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );

    context.read<ProfileCubit>().updateProfile(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
          licenseNumber: _licenseController.text.trim(),
        ).then((success) {
      Navigator.of(context).pop(); // Close loading dialog
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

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
        children: [
          // Profile Avatar with CircleAvatar
          CircleAvatar(
            radius: 50,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              widget.user.firstName.isNotEmpty
                  ? widget.user.firstName[0].toUpperCase()
                  : 'U',
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Display Mode
          if (!widget.isEditing)
            Column(
              children: [
                Text(
                  '${widget.user.firstName} ${widget.user.lastName}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.user.email,
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Divider(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.1),
                  height: 32,
                ),
                _InfoRow(
                  icon: Icons.person_outline,
                  label: AppLocalizations.of(context)!.firstName,
                  value: widget.user.firstName,
                ),
                const SizedBox(height: 20),
                _InfoRow(
                  icon: Icons.person_outline,
                  label: AppLocalizations.of(context)!.lastName,
                  value: widget.user.lastName,
                ),
                const SizedBox(height: 20),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: AppLocalizations.of(context)!.emailAddress,
                  value: widget.user.email,
                ),
                if (widget.user.phone != null && widget.user.phone!.isNotEmpty)
                  const SizedBox(height: 20),
                if (widget.user.phone != null && widget.user.phone!.isNotEmpty)
                  _InfoRow(
                    icon: Icons.phone_outlined,
                    label: AppLocalizations.of(context)!.phone,
                    value: widget.user.phone!,
                  ),
                if (widget.user.licenseNumber != null &&
                    widget.user.licenseNumber!.isNotEmpty)
                  const SizedBox(height: 20),
                if (widget.user.licenseNumber != null &&
                    widget.user.licenseNumber!.isNotEmpty)
                  _InfoRow(
                    icon: Icons.card_membership_outlined,
                    label: AppLocalizations.of(context)!.license,
                    value: widget.user.licenseNumber!,
                  ),
                const SizedBox(height: 24),
                CustomButton(
                  label: AppLocalizations.of(context)!.editProfile,
                  onPressed: widget.onEdit,
                  height: 48,
                ),
              ],
            )
          // Edit Mode
          else
            Column(
              children: [
                CustomTextField(
                  controller: _firstNameController,
                  label: AppLocalizations.of(context)!.firstName,
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _lastNameController,
                  label: AppLocalizations.of(context)!.lastName,
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _phoneController,
                  label: AppLocalizations.of(context)!.phone,
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _licenseController,
                  label: AppLocalizations.of(context)!.license,
                  prefixIcon: Icons.card_membership,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: AppLocalizations.of(context)!.cancel,
                        onPressed: () {
                          _firstNameController.text = widget.user.firstName;
                          _lastNameController.text = widget.user.lastName;
                          _phoneController.text = widget.user.phone ?? '';
                          _licenseController.text =
                              widget.user.licenseNumber ?? '';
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
                        onPressed: _saveProfile,
                        height: 48,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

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
