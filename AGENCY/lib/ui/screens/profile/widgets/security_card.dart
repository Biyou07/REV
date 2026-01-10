import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../BLOC/profile/profile_cubit.dart';
import '../../../../BLOC/profile/profile_state.dart';
import '../../../../generated/l10n/app_localizations.dart';
import 'profile_card.dart';

class SecurityCard extends StatelessWidget {
  final ProfileState state;
  final TextEditingController currentPassController;
  final TextEditingController newPassController;
  final TextEditingController confirmPassController;

  const SecurityCard({
    super.key,
    required this.state,
    required this.currentPassController,
    required this.newPassController,
    required this.confirmPassController,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      child: Column(
        children: [
          InkWell(
            onTap: () => context.read<ProfileCubit>().toggleChangePassword(),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                children: [
                  _buildIconBox(context, Icons.security, color: Colors.red),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.security,
                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                   Icon(state.isChangingPassword ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                const Divider(),
                const SizedBox(height: 16),
                 TextFormField(
                    controller: currentPassController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.currentPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPassController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.newPassword,
                      prefixIcon: const Icon(Icons.lock_reset),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmPassController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.confirmNewPassword,
                      prefixIcon: const Icon(Icons.done_all),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => context.read<ProfileCubit>().toggleChangePassword(),
                        child: Text(AppLocalizations.of(context)!.cancel),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (newPassController.text != confirmPassController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(content: Text(AppLocalizations.of(context)!.passwordsDoNotMatch)),
                            );
                            return;
                          }
                          context.read<ProfileCubit>().changePassword(
                            currentPassword: currentPassController.text,
                            newPassword: newPassController.text,
                          );
                          currentPassController.clear();
                          newPassController.clear();
                          confirmPassController.clear();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: state.isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text(AppLocalizations.of(context)!.updatePassword),
                      ),
                    ],
                  ),
              ],
            ),
            crossFadeState: state.isChangingPassword ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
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
}
