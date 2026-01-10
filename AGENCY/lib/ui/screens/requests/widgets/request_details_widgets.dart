import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants.dart';
import '../../../../entities/rental_request.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RequestSectionTitle extends StatelessWidget {
  final String title;

  const RequestSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class RequestInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isHighlighted;

  const RequestInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: isHighlighted
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: isHighlighted
                        ? FontWeight.bold
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RequestInfoCard extends StatelessWidget {
  final List<Widget> children;

  const RequestInfoCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 1,
                color: AppColors.textSecondary.withValues(alpha: 0.1),
              ),
          ],
        ],
      ),
    );
  }
}

class RequestTimelineCard extends StatelessWidget {
  final RentalRequest request;

  const RequestTimelineCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTimelineItem(
            AppLocalizations.of(context)!.startDate,
            DateFormat('EEEE, MMM d, y').format(request.rentalInfo.startDate),
            DateFormat('HH:mm').format(request.rentalInfo.startDate),
            Icons.play_circle_outline,
            true,
          ),
          Container(
            margin: const EdgeInsets.only(left: 20),
            height: 40,
            width: 2,
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
          _buildTimelineItem(
            AppLocalizations.of(context)!.duration,
            '${request.rentalInfo.durationDays} ${AppLocalizations.of(context)!.days}',
            '',
            Icons.access_time,
            false,
          ),
          Container(
            margin: const EdgeInsets.only(left: 20),
            height: 40,
            width: 2,
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
          _buildTimelineItem(
            AppLocalizations.of(context)!.endDate,
            DateFormat('EEEE, MMM d, y').format(request.rentalInfo.endDate),
            DateFormat('HH:mm').format(request.rentalInfo.endDate),
            Icons.stop_circle_outlined,
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String label,
    String date,
    String time,
    IconData icon,
    bool showTime,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 24, color: AppColors.primary),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                date,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (showTime && time.isNotEmpty)
                Text(
                  time,
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class RequestPricingCard extends StatelessWidget {
  final RentalRequest request;

  const RequestPricingCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final pricePerDay = (request.car['pricing'] as Map)['pricePerDay'] as int;
    final days = request.rentalInfo.durationDays;
    final total = request.rentalInfo.totalPrice;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.pricePerDay,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              Text(
                '\$$pricePerDay',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.numberOfDays,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              Text(
                '$days ${AppLocalizations.of(context)!.days}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(
            color: AppColors.primary.withValues(alpha: 0.3),
            thickness: 1,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.totalPrice,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$$total',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
