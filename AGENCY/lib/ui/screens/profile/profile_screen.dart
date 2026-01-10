import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../BLOC/profile/profile_cubit.dart';
import '../../../BLOC/profile/profile_state.dart';
import '../../../entities/agency_profile.dart';
import '../../../core/constants.dart';
import '../../../repositories/agency_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit(AgencyRepository()),
      child: const _ProfileScreenContent(),
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.surface,
        actions: [
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state.isEditing) {
                return TextButton(
                  onPressed: () => context.read<ProfileCubit>().toggleEdit(),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.error)),
                );
              }
              return IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.read<ProfileCubit>().toggleEdit(),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state.isLoading && state.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null && state.profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.error!, style: const TextStyle(color: AppColors.error)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<ProfileCubit>().loadProfile(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state.profile == null) {
            return const Center(child: Text('No profile data'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _ProfileContent(profile: state.profile!, state: state),
          );
        },
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final AgencyProfile profile;
  final ProfileState state;

  const _ProfileContent({required this.profile, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Profile Picture
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Text(
              profile.initials,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // Agency Header
        Text(profile.agencyName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const SizedBox(width: 4),
            Text(profile.averageRating.toStringAsFixed(1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(width: 8),
            Text('(${profile.reviewsCount} reviews)', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 32),
        
        // Profile Form
        if (state.isEditing)
          _ProfileEditForm(profile: profile)
        else
          _ProfileView(profile: profile),

        const SizedBox(height: 24),
        if (!state.isEditing) _buildChangePasswordSection(context, state),
        
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(state.error!, style: const TextStyle(color: AppColors.error), textAlign: TextAlign.center),
          ),
      ],
    );
  }

  Widget _buildChangePasswordSection(BuildContext context, ProfileState state) {
    return Column(
      children: [
        OutlinedButton.icon(
          onPressed: () => context.read<ProfileCubit>().toggleChangePassword(),
          icon: const Icon(Icons.lock_outline),
          label: const Text('Change Password'),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
        ),
        if (state.isChangingPassword) ...[
          const SizedBox(height: 16),
          _ChangePasswordForm(),
        ],
      ],
    );
  }
}
