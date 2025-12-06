import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/rental.dart';
import '../../../../Bloc/rental_cubit.dart';
import '../../../../Bloc/rental_state.dart';
import '../../widgets/app_bottom_nav.dart';

class MyRentalsScreen extends StatelessWidget {
  const MyRentalsScreen({super.key});

  void _deleteRental(BuildContext context, String rentalId) {
    context.read<RentalCubit>().deleteRental(rentalId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rental deleted successfully'),
        backgroundColor: Color(0xFF2ECC71),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Icon(Icons.arrow_back_ios, color: Colors.white),
        title: const Text(
          'My rentals',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<RentalProvider>(
        builder: (context, provider, child) {
          final rentals = provider.rentals;

          if (rentals.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 80,
                    color: Colors.white24,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No rentals yet',
                    style: TextStyle(
                      color: Colors.white54,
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
              return _RentalCard(rental: rental);
            },
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF121216),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BottomNavIcon(
                  icon: Icons.search,
                  label: 'Search',
                  isActive: false,
                ),
                _BottomNavIcon(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  isActive: false,
                ),
                _BottomNavIcon(
                  icon: Icons.directions_car,
                  label: 'My Rentals',
                  isActive: true,
                ),
                _BottomNavIcon(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  isActive: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RentalCard extends StatelessWidget {
  final Rental rental;
  final VoidCallback onDelete;

  const _RentalCard({
    required this.rental,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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
          // Car image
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
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.24),
                      size: 64,
                    ),
                  ),
                );
              },
            ),
          ),
          // Card content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and status chip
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
                // Dates
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Route
                Row(
                  children: [
                    Icon(Icons.place, color: theme.colorScheme.onSurface.withValues(alpha: 0.6), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${rental.pickupLocation} → ${rental.dropoffLocation}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${NumberFormat('#,###').format(price)} DA',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: AppLocalizations.of(context)!.view,
                        icon: Icons.visibility,
                        color: theme.colorScheme.onSurface,
                        textColor: theme.colorScheme.onSurface,
                        isOutlined: true,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            '/car-details',
                            arguments: rental,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionButton(
                        label: AppLocalizations.of(context)!.modify,
                        icon: Icons.edit,
                        color: theme.colorScheme.primary,
                        textColor: theme.colorScheme.onPrimary,
                        isOutlined: false,
                        onTap: () {
                          final l10n = AppLocalizations.of(context)!;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Modify rental feature coming soon'),
                              duration: Duration(seconds: 1),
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
                      onTap: () => _showDeleteConfirmation(context),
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

  void _showDeleteConfirmation(BuildContext context, RentalProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF121216),
        title: const Text(
          'Delete Rental?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this rental? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rental deleted successfully'),
                  backgroundColor: Color(0xFF2ECC71),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B30),
            ),
            child: Text(l10n.delete),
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

// bottom nav handled by AppBottomNavBar
