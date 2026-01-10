import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui';
import '../../../core/constants.dart';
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
import 'widgets/profile_header.dart';
import 'widgets/agency_details_card.dart';
import 'widgets/statistics_card.dart';
import 'widgets/security_card.dart';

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
                    gradient: AppGradients.backgroundOverlay(context),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 100, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileHeader(state: state),
                    const SizedBox(height: 32),
                    _buildAnimatedSection(
                      child: AgencyDetailsCard(
                        state: state,
                        nameController: _nameController,
                        phoneController: _phoneController,
                        addressController: _addressController,
                      ),
                    ),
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
                      child: StatisticsCard(state: state),
                    ),
                    const SizedBox(height: 24),
                     _buildAnimatedSection(
                      delay: 400,
                      child: SecurityCard(
                        state: state,
                        currentPassController: _currentPassController,
                        newPassController: _newPassController,
                        confirmPassController: _confirmPassController,
                      ),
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
