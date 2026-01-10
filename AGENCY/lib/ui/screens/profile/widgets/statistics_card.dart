import 'package:flutter/material.dart';
import '../../../../BLOC/profile/profile_state.dart';
import '../../../../generated/l10n/app_localizations.dart';
import 'profile_card.dart';

class StatisticsCard extends StatelessWidget {
  final ProfileState state;

  const StatisticsCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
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

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 14, color: color.withOpacity(0.8))),
        ],
      ),
    );
  }
}
