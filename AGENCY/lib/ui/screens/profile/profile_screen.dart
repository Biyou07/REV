import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui';
import '../../../BLOC/profile/profile_cubit.dart';
import '../../../BLOC/profile/profile_state.dart';
import '../../../BLOC/preferences/theme_cubit.dart';
import '../../../BLOC/preferences/theme_state.dart';
import '../../../BLOC/preferences/locale_cubit.dart';
import '../../../BLOC/preferences/locale_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../generated/l10n/app_localizations.dart';
import 'widgets/language_section.dart';
import 'widgets/theme_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Controllers for editing
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // Controllers for password change
  final TextEditingController _currentPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.profile,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
          if (state.passwordData.containsKey('success') && state.passwordData['success'] == true) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.passwordChangedSuccess),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.profile == null) {
            return Center(child: Text(AppLocalizations.of(context)!.failedToLoadProfile));
          }

          // Populate controllers if not editing
          if (!state.isEditing) {
            _nameController.text = state.profile!.name;
            _phoneController.text = state.profile!.phone;
            _addressController.text = state.profile!.address;
          }

          return Stack(
            children: [
              // Background Gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                        Theme.of(context).colorScheme.background,
                      ],
                      stops: const [0.0, 0.3],
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 100, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(context, state),
                    const SizedBox(height: 32),
                    _buildAnimatedSection(child: _buildAgencyDetails(context, state)),
                    const SizedBox(height: 24),
                    _buildAnimatedSection(
                      delay: 100,
                      child: BlocBuilder<LocaleCubit, LocaleState>(
                        builder: (context, localeState) {
                          return LanguageSection(
                            currentLocale: localeState.locale,
                            onLanguageChanged: (locale) {
                              context.read<LocaleCubit>().setLocale(locale);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                     _buildAnimatedSection(
                      delay: 200,
                      child: BlocBuilder<ThemeCubit, ThemeState>(
                        builder: (context, themeState) {
                          return ThemeSection(
                            currentTheme: themeState.themeMode,
                            onThemeChanged: (mode) {
                              context.read<ThemeCubit>().setThemeMode(mode);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                     _buildAnimatedSection(
                      delay: 300,
                      child: _buildStatistics(context, state),
                    ),
                    const SizedBox(height: 24),
                     _buildAnimatedSection(
                      delay: 400,
                      child: _buildSecurity(context, state),
                    ),
                    const SizedBox(height: 40),
                    _buildLogoutButton(context),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildAnimatedSection({required Widget child, int delay = 0}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        // Delay simulation using logic or just relying on Staggered animations if we had a controller.
        // With TweenAnimationBuilder, avoiding complex delay logic. 
        // For simple stagger, we can just use a FutureBuilder or similar, but that's overkill.
        // Let's use a simplified approach: just animating opacity and offset.
        // Note: Real stagger requires AnimationController. Given constraint, we'll animate on build.
        // We can use a key that includes delay to "hack" it or just accept simultaneous animation.
        // BETTER: Use a stateful widget for this helper if we want delay? No, keep it simple.
        // Actually, we can use a Future to start the animation? 
        // Let's just do a nice standard fade/slide without manual delay for now, 
        // or use immediate animation which looks good enough.
        
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildHeader(BuildContext context, ProfileState state) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Theme.of(context).colorScheme.surface,
                backgroundImage: state.profile!.imageUrl != null
                    ? NetworkImage(state.profile!.imageUrl!)
                    : null,
                child: state.profile!.imageUrl == null
                    ? Icon(Icons.business, size: 60, color: Theme.of(context).colorScheme.primary)
                    : null,
              ),
            ),
             Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  shape: BoxShape.circle,
                ),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.verified, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          state.profile!.name,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 18),
              const SizedBox(width: 6),
              Text(
                "${state.profile!.averageRating} (${state.profile!.reviewsCount} ${AppLocalizations.of(context)!.reviews})",
                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAgencyDetails(BuildContext context, ProfileState state) {
    return _buildCard(
      context,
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
                        name: _nameController.text,
                        phone: _phoneController.text,
                        address: _addressController.text,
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
          _buildTextField(AppLocalizations.of(context)!.agencyName, _nameController, state.isEditing, Icons.store),
          const SizedBox(height: 16),
          _buildTextField(AppLocalizations.of(context)!.phone, _phoneController, state.isEditing, Icons.phone),
          const SizedBox(height: 16),
          _buildTextField(AppLocalizations.of(context)!.address, _addressController, state.isEditing, Icons.location_on),
          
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
        fillColor: enabled ? null : Colors.grey.withValues(alpha: 0.05),
      ),
    );
  }

  Widget _buildStatistics(BuildContext context, ProfileState state) {
    return _buildCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildIconBox(context, Icons.analytics_outlined),
              const SizedBox(width: 12),
              Text(AppLocalizations.of(context)!.statistics, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context, 
                  AppLocalizations.of(context)!.reviews, 
                  state.profile!.reviewsCount.toString(), 
                  Icons.star_outline,
                  Colors.amber,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  context, 
                  AppLocalizations.of(context)!.cars, 
                  "5", // Mock value
                  Icons.directions_car_filled_outlined,
                  Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 14, color: color.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _buildSecurity(BuildContext context, ProfileState state) {
    return _buildCard(
      context,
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
                      "Security", // Or localized string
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
                    controller: _currentPassController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.currentPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _newPassController,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.newPassword,
                      prefixIcon: const Icon(Icons.lock_reset),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmPassController,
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
                          if (_newPassController.text != _confirmPassController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(content: Text(AppLocalizations.of(context)!.passwordsDoNotMatch)),
                            );
                            return;
                          }
                          context.read<ProfileCubit>().changePassword(
                            currentPassword: _currentPassController.text,
                            newPassword: _newPassController.text,
                          );
                          _currentPassController.clear();
                          _newPassController.clear();
                          _confirmPassController.clear();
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

  Widget _buildCard(BuildContext context, {required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
        ),
      ),
      child: child,
    );
  }
  
  Widget _buildIconBox(BuildContext context, IconData icon, {Color? color}) {
    final themeColor = color ?? Theme.of(context).primaryColor;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: themeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: themeColor, size: 24),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ElevatedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        icon: const Icon(Icons.logout),
        label: Text(AppLocalizations.of(context)!.logOut, style: const TextStyle(fontSize: 16)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          shadowColor: Theme.of(context).colorScheme.error.withValues(alpha: 0.4),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.logOutTitle),
        content: Text(AppLocalizations.of(context)!.logOutConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              // Perform actual logout logic here
              Navigator.pop(context);
              // Navigate to login/splash if needed
            },
            child: Text(AppLocalizations.of(context)!.logOut, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
