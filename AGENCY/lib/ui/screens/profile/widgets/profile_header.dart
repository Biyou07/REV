import 'package:flutter/material.dart';
import '../../../../core/constants.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../BLOC/profile/profile_state.dart';

class ProfileHeader extends StatelessWidget {
  final ProfileState state;

  const ProfileHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.profile == null) return const SizedBox.shrink();

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  AppShadows.glow(Theme.of(context).colorScheme.primary),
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
            color: AppColors.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.warning.withOpacity(0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, color: AppColors.warning, size: 18),
              const SizedBox(width: 6),
              Text(
                "${state.profile!.averageRating} (${state.profile!.reviewsCount} ${AppLocalizations.of(context)!.reviews})",
                style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
