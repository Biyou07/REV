import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rev/Bloc/profile_state/profile_cubit.dart';
import 'package:rev/Bloc/profile_state/profile_state.dart';
import 'package:rev/Bloc/prefrences_state/theme_cubit.dart';
import 'package:rev/Bloc/prefrences_state/theme_state.dart';
import 'package:rev/data/repos/user_repository.dart';
import 'package:rev/Bloc/rental_state/rental_cubit.dart';
import 'package:rev/Bloc/rental_state/rental_state.dart';
import 'package:rev/Bloc/prefrences_state/locale_cubit.dart';
import 'package:rev/Bloc/prefrences_state/locale_state.dart';
import 'package:rev/routes/app_routes.dart';
import '../../shared_widgets/app_bottom_nav.dart';
import '../../shared_widgets/custom_button.dart';
import 'widgets/user_info_section.dart';
import 'widgets/statistics_section.dart';
import 'widgets/change_password_section.dart';
import 'widgets/theme_section.dart';
import 'widgets/language_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Reload user data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileCubit>().loadUser();
    });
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
          'Profile',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocListener<ProfileCubit, ProfileState>(
        listener: (context, state) {
          // Sync theme and language from user data to ThemeCubit and LocaleCubit
          if (state.user != null && !state.isLoading) {
            final user = state.user!;
            
            // Sync theme
            if (user.theme != null) {
              AppThemeMode? themeMode;
              if (user.theme == 'Light') {
                themeMode = AppThemeMode.light;
              } else if (user.theme == 'Dark') {
                themeMode = AppThemeMode.dark;
              } else if (user.theme == 'System') {
                themeMode = AppThemeMode.system;
              }
              if (themeMode != null && context.read<ThemeCubit>().state.themeMode != themeMode) {
                context.read<ThemeCubit>().setThemeMode(themeMode);
              }
            }
            
            // Sync language
            if (user.language != null) {
              final locale = Locale(user.language!);
              if (context.read<LocaleCubit>().state.locale.languageCode != user.language) {
                context.read<LocaleCubit>().setLocale(locale);
              }
            }
          }
        },
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, profileState) {
            final user = profileState.user;

            if (profileState.isLoading && user == null) {
              return Center(
                child: CircularProgressIndicator(
                  color: theme.colorScheme.primary,
                ),
              );
            }

            if (user == null) {
              return Center(
                child: Text(
                  'No user data available',
                  style: TextStyle(color: theme.colorScheme.onSurface),
                ),
              );
            }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                // --- User Info ---
                UserInfoSection(
                  user: user,
                  isEditing: profileState.isEditing,
                  onEdit: () => context.read<ProfileCubit>().startEditing(),
                  onSave: (name) => context.read<ProfileCubit>().updateName(name),
                  onCancel: () => context.read<ProfileCubit>().cancelEditing(),
                ),
                const SizedBox(height: 20),

                // --- Statistics ---
                BlocBuilder<RentalCubit, RentalState>(
                  builder: (context, rentalState) {
                    return StatisticsSection(rentals: rentalState.rentals);
                  },
                ),
                const SizedBox(height: 20),

                // --- Change Password ---
                ChangePasswordSection(
                  isChangingPassword: profileState.isChangingPassword,
                  onStartChange: () =>
                      context.read<ProfileCubit>().startChangingPassword(),
                  onCancel: () =>
                      context.read<ProfileCubit>().cancelChangingPassword(),
                ),
                const SizedBox(height: 16),

                // --- Theme Settings ---
                // This BlocBuilder listens to ThemeCubit changes
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return ThemeSection(
                      currentTheme: themeState.themeMode,
                      onThemeChanged: (mode) {
                        context.read<ThemeCubit>().setThemeMode(mode);
                        // Save to database
                        final userId = profileState.user?.id;
                        if (userId != null) {
                          final themeString = mode == AppThemeMode.light
                              ? 'Light'
                              : mode == AppThemeMode.dark
                                  ? 'Dark'
                                  : 'System';
                          context.read<ProfileCubit>().updateTheme(themeString);
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),

                // --- Language Settings ---
                BlocBuilder<LocaleCubit, LocaleState>(
                  builder: (context, localeState) {
                    return LanguageSection(
                      currentLocale: localeState.locale,
                      onLanguageChanged: (locale) {
                        context.read<LocaleCubit>().setLocale(locale);
                        // Save to database
                        final userId = profileState.user?.id;
                        if (userId != null) {
                          context.read<ProfileCubit>().updateLanguage(locale.languageCode);
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),

                // --- Logout Button ---
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: CustomButton(
                    label: 'Log Out',
                    onPressed: () => _showLogoutDialog(context),
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                ),
              ],
            ),
          );
          },
        ),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Log Out',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to log out?',
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 16,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<ProfileCubit>().logout();
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.welcome,
                (route) => false,
              );
            },
            child: const Text(
              'Log Out',
              style: TextStyle(
                color: Color(0xFFE74C3C),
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