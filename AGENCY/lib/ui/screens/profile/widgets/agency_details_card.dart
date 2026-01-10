import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../BLOC/profile/profile_cubit.dart';
import '../../../../BLOC/profile/profile_state.dart';
import '../../../../generated/l10n/app_localizations.dart';
import 'profile_card.dart';

class AgencyDetailsCard extends StatelessWidget {
  final ProfileState state;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;

  const AgencyDetailsCard({
    super.key,
    required this.state,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildIconBox(context, Icons.business),
                  const SizedBox(width: 12),
                  Text(
                    AppLocalizations.of(context)!.agencyDetails,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: state.isEditing ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceVariant,
                  foregroundColor: state.isEditing ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                icon: Icon(state.isEditing ? Icons.save : Icons.edit),
                onPressed: () {
                  if (state.isEditing) {
                    context.read<ProfileCubit>().updateProfile(
                      state.profile!.copyWith(
                        name: nameController.text,
                        phone: phoneController.text,
                        address: addressController.text,
                      ),
                    );
                  } else {
                    context.read<ProfileCubit>().toggleEdit();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildTextField(AppLocalizations.of(context)!.agencyName, nameController, state.isEditing, Icons.store),
          const SizedBox(height: 16),
          _buildTextField(AppLocalizations.of(context)!.phone, phoneController, state.isEditing, Icons.phone),
          const SizedBox(height: 16),
          _buildTextField(AppLocalizations.of(context)!.address, addressController, state.isEditing, Icons.location_on),
          
          if (!state.isEditing) ...[
             const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(height: 1)),
            _buildReadOnlyInfo(Icons.email_outlined, AppLocalizations.of(context)!.email, state.profile!.email),
            if (state.profile!.licenseNumber != null) ...[
              const SizedBox(height: 12),
              _buildReadOnlyInfo(Icons.badge_outlined, AppLocalizations.of(context)!.license, state.profile!.licenseNumber!),
            ],
          ],

           if (state.isEditing)
             Align(
               alignment: Alignment.centerRight,
               child: TextButton.icon(
                   onPressed: () => context.read<ProfileCubit>().toggleEdit(),
                   icon: const Icon(Icons.close),
                   label: Text(AppLocalizations.of(context)!.cancel)),
             ),
        ],
      ),
    );
  }

  Widget _buildIconBox(BuildContext context, IconData icon, {Color? color}) {
    final themeColor = color ?? Theme.of(context).primaryColor;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: themeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: themeColor, size: 24),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, bool enabled, IconData icon) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      style: TextStyle(color: enabled ? null : Colors.grey.shade600),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: enabled ? null : Colors.grey.shade400),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: enabled ? null : Colors.grey.withOpacity(0.05),
      ),
    );
  }

  Widget _buildReadOnlyInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}
