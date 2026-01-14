import 'package:flutter/material.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../generated/l10n/app_localizations.dart';
import 'package:intl/intl.dart' as intl;

class StatisticsSection extends StatelessWidget {
  final List<Rental> rentals;

  const StatisticsSection({required this.rentals});

  int _getTotalRentals() => rentals.length;

  int _getActiveRentals() {
    // Active = reserved, rented, or pending_approval
    return rentals
        .where((r) =>
            r.status == RentalStatus.reserved ||
            r.status == RentalStatus.rented ||
            r.status == RentalStatus.pendingApproval)
        .length;
  }

  int _getCompletedRentals() {
    return rentals.where((r) => r.status == RentalStatus.completed).length;
  }

  int _getOverdueRentals() {
    // Overdue status from database
    return rentals.where((r) => r.status == RentalStatus.overdue).length;
  }

  int _getCancelledRentals() {
    // Only cancelled status
    return rentals.where((r) => r.status == RentalStatus.cancelled).length;
  }

  double _getTotalSpent() {
    return rentals
        .where((r) => r.status == RentalStatus.completed)
        .fold(0.0, (sum, rental) => sum + rental.price);
  }

  String _formatMoney(BuildContext context, double amount) {
    final locale = Localizations.localeOf(context).toString();
    final compact = intl.NumberFormat.compact(locale: locale).format(amount);
    return '$compact ${AppLocalizations.of(context)!.da}';
  }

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  Icons.analytics_outlined,
                  color: primaryColor,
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
          // Row 1: Total & Active
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: AppLocalizations.of(context)!.total,
                  value: _getTotalRentals().toString(),
                  icon: Icons.directions_car,
                  color: const Color(0xFF7A3BE6),
                  subtitle: AppLocalizations.of(context)!.rentals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: AppLocalizations.of(context)!.active,
                  value: _getActiveRentals().toString(),
                  icon: Icons.pending_actions,
                  color: const Color(0xFF2ECC71),
                  subtitle: AppLocalizations.of(context)!.ongoing,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Row 2: Completed & Overdue
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Completed',
                  value: _getCompletedRentals().toString(),
                  icon: Icons.check_circle,
                  color: const Color(0xFF3498DB),
                  subtitle: AppLocalizations.of(context)!.rentals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: AppLocalizations.of(context)!.overdue,
                  value: _getOverdueRentals().toString(),
                  icon: Icons.warning_amber_rounded,
                  color: const Color(0xFFFFA500),
                  subtitle: AppLocalizations.of(context)!.rentals,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Row 3: Cancelled & Total Spent
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: AppLocalizations.of(context)!.cancelled,
                  value: _getCancelledRentals().toString(),
                  icon: Icons.cancel,
                  color: const Color(0xFFE74C3C),
                  subtitle: AppLocalizations.of(context)!.rentals,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: AppLocalizations.of(context)!.totalPrice,
                  value: _formatMoney(context, _getTotalSpent()),
                  icon: Icons.account_balance_wallet,
                  color: const Color(0xFF9B59B6),
                  subtitle: AppLocalizations.of(context)!.da,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.5,
        ),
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
              fontSize: 32,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.9),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
