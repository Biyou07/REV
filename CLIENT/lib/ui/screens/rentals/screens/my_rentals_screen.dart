import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/rentals_state/rentals_cubit.dart';
import '../../../../Bloc/rentals_state/rentals_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key});

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  @override
  void initState() {
    super.initState();
    print('\n📱 SCREEN: MyRentalsScreen.initState() - Loading rentals...');
    // Reload rentals when screen is displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RentalsCubit>().loadRentals();
    });
  }

  @override
  Widget build(BuildContext context) {
    print('📱 SCREEN: MyRentalsScreen.build() called');
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)?.myRentals ?? 'My rentals',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<RentalsCubit, RentalsState>(
        builder: (context, state) {
          print(
              '📱 SCREEN: RentalsCubit state updated - Loading: ${state.isLoading}, Error: ${state.error}, Rentals count: ${state.rentals.length}');

          if (state.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            );
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.error!,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<RentalsCubit>().loadRentals(),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          final rentals = state.rentals;

          if (rentals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 80,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.24),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.noRentalsYet,
                    style: TextStyle(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.54),
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: rentals.length,
            itemBuilder: (context, index) {
              final rental = rentals[index];
              return _RentalCard(
                rental: rental,
                onDelete: () => _showDeleteConfirmation(
                  context,
                  context.read<RentalsCubit>(),
                  rental.id,
                ),
              );
            },
          );
        },
      ),
      // FIX END
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, RentalsCubit cubit, int rentalId) {
    final dialogTheme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogTheme.colorScheme.surface,
        title: Text(
          l10n?.deleteRental ?? 'Delete Rental?',
          style: TextStyle(color: dialogTheme.colorScheme.onSurface),
        ),
        content: Text(
          l10n?.areYouSureDeleteRental ??
              'Are you sure you want to delete this rental? This action cannot be undone.',
          style: TextStyle(
              color: dialogTheme.colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              l10n?.cancel ?? 'Cancel',
              style: TextStyle(
                  color: dialogTheme.colorScheme.onSurface
                      .withValues(alpha: 0.54)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.deleteRental(rentalId);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n?.rentalDeletedSuccessfully ??
                      'Rental deleted successfully'),
                  backgroundColor: const Color(0xFF2ECC71),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: dialogTheme.colorScheme.error,
            ),
            child: Text(l10n?.delete ?? 'Delete'),
          ),
        ],
      ),
    );
  }
}

// ... The rest of your _RentalCard, _StatusChip, etc. remain unchanged
class _RentalCard extends StatelessWidget {
  final Rental rental;
  final VoidCallback onDelete;

  const _RentalCard({
    required this.rental,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Added safety check for l10n
    final l10n = AppLocalizations.of(context);

    final String title = rental.title;
    final String imageUrl = rental.imageAsset;
    final double price = rental.price;
    final RentalStatus status = rental.status;
    final DateTime startDate = rental.startDate;
    final DateTime endDate = rental.endDate;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Image.network(
              imageUrl,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 180,
                  color: theme.colorScheme.surfaceVariant,
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.24),
                      size: 64,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _StatusChip(
                      status: _getStatusText(status),
                      color: _getStatusColor(status),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: TextStyle(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.place,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${rental.pickupLocation} → ${rental.dropoffLocation}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${NumberFormat('#,###').format(price)} ${l10n?.dzd ?? 'DZD'}',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: l10n?.view ?? 'View',
                        icon: Icons.visibility,
                        color: theme.colorScheme.onSurface,
                        textColor: theme.colorScheme.onSurface,
                        isOutlined: true,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            '/car-details',
                            arguments: rental
                                .carId, // Pass car ID instead of rental object
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionButton(
                        label: l10n?.modify ?? 'Modify',
                        icon: Icons.edit,
                        color: theme.colorScheme.primary,
                        textColor: theme.colorScheme.onPrimary,
                        isOutlined: false,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppLocalizations.of(context)!
                                  .modifyRentalComingSoon),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      label: '',
                      icon: Icons.delete_outline,
                      color: theme.colorScheme.error,
                      textColor: theme.colorScheme.onError,
                      isOutlined: false,
                      onTap: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusChip({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color textColor;
  final bool isOutlined;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.textColor,
    required this.isOutlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color,
            width: isOutlined ? 1.5 : 0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 18),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _getStatusText(RentalStatus status) {
  switch (status) {
    case RentalStatus.active:
      return 'Active';
    case RentalStatus.completed:
      return 'Completed';
    case RentalStatus.cancelled:
      return 'Canceled';
  }
}

Color _getStatusColor(RentalStatus status) {
  switch (status) {
    case RentalStatus.active:
      return const Color(0xFF3498DB); // Blue
    case RentalStatus.completed:
      return const Color(0xFF2ECC71); // Green
    case RentalStatus.cancelled:
      return const Color(0xFFE74C3C); // Red
  }
}
