import 'package:flutter/material.dart';
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'dart:convert';
import '../../../../domain/entities/rental.dart';
import '../../widgets/app_bottom_nav.dart';
========
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';
import '../../../../Bloc/rental_state/rental_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key});

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  final List<Map<String, dynamic>> _rentals = [];

  @override
  void initState() {
    super.initState();
    _loadRentalsData();
  }

  Future<void> _loadRentalsData() async {
    try {
      final String raw = await rootBundle
          .loadString('lib/data/datasources/local/data_sample.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;

      setState(() {
        // Load first 8 cars as sample rentals
        _rentals.addAll(
            list.take(8).map((car) => car as Map<String, dynamic>).toList());
      });
    } catch (e) {
      // Handle error silently
    }
  }

  void _deleteRental(int index) {
    setState(() {
      _rentals.removeAt(index);
    });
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
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'My rentals',
========
          icon: Icon(Icons.arrow_back_ios, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)?.myRentals ?? 'My rentals',
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
      body: _rentals.isEmpty
          ? const Center(
========
      // FIX START: Use BlocBuilder instead of Consumer
      body: BlocBuilder<RentalCubit, RentalState>(
        builder: (context, state) {
          final rentals = state.rentals;

          if (rentals.isEmpty) {
            return Center(
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _rentals.length,
              itemBuilder: (context, index) {
                final carData = _rentals[index];
                return _RentalCard(
                  carData: carData,
                  onDelete: () => _deleteRental(index),
                );
              },
            ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
========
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
                  context.read<RentalCubit>(),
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
      BuildContext context, RentalCubit cubit, int rentalId) {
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
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
    );
  }
}

// ... The rest of your _RentalCard, _StatusChip, etc. remain unchanged
class _RentalCard extends StatelessWidget {
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
  final Map<String, dynamic> carData;
  final VoidCallback onDelete;

  const _RentalCard({
    required this.carData,
========
  final Rental rental;
  final VoidCallback onDelete;

  const _RentalCard({
    required this.rental,
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
    final String carMake = carData['car_make'] ?? '';
    final String carModel = carData['car_model'] ?? '';
    final int carYear = carData['car_year'] ?? 0;
    final String imageUrl = carData['image_url'] ?? '';
    final String title = '$carMake $carModel $carYear';

    // Get pricing info
    final pricing = carData['pricing'] as List<dynamic>?;
    final double price = pricing != null && pricing.isNotEmpty
        ? ((pricing[0] as Map<String, dynamic>)['price'] as num).toDouble() *
            1000
        : 0.0;
    final int days = pricing != null && pricing.isNotEmpty
        ? (pricing[0] as Map<String, dynamic>)['days'] as int
        : 0;

    // Generate sample rental dates
    final statuses = [
      RentalStatus.active,
      RentalStatus.completed,
      RentalStatus.cancelled
    ];
    final status = statuses[0]; // Default to active
    final startDate = DateTime.now();
    final endDate = DateTime.now().add(Duration(days: days));
========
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
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart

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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
          // Car image
========
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                  color: const Color(0xFF1A1A1D),
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.white24,
========
                  color: theme.colorScheme.surfaceVariant,
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.24),
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                        style: const TextStyle(
                          color: Colors.white,
========
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                    const Icon(Icons.calendar_today,
                        color: Colors.white54, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: const TextStyle(
                        color: Colors.white70,
========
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
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                        'Downtown → Airport',
                        style: const TextStyle(
                          color: Colors.white70,
========
                        '${rental.pickupLocation} → ${rental.dropoffLocation}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                      '${NumberFormat('#,###').format(price)} DA',
                      style: const TextStyle(
                        color: Color(0xFF7A3BE6),
========
                      '${NumberFormat('#,###').format(price)} ${l10n?.dzd ?? 'DZD'}',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                          // Create a Rental object for navigation
                          final rental = Rental(
                            id: carData['id']?.toString() ??
                                DateTime.now().toString(),
                            title: title,
                            status: status,
                            startDate: startDate,
                            endDate: endDate,
                            pickupLocation: 'Downtown',
                            dropoffLocation: 'Airport',
                            price: price,
                            imageAsset: imageUrl,
                            provider: carData['agency_name'] ?? 'Provider',
                            rating:
                                (carData['reviews'] as num?)?.toDouble() ?? 0.0,
                          );
                          Navigator.of(context).pushNamed(
                            '/car-details',
                            arguments: rental,
========
                          Navigator.of(context).pushNamed(
                            '/car-details',
                            arguments: rental
                                .carId, // Pass car ID instead of rental object
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                            const SnackBar(
                              content:
                                  Text('Modify rental feature coming soon'),
                              duration: Duration(seconds: 1),
========
                            SnackBar(
                              content: Text(AppLocalizations.of(context)!
                                  .modifyRentalComingSoon),
                              duration: const Duration(seconds: 1),
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
                      onTap: () => _showDeleteConfirmation(context),
========
                      onTap: onDelete,
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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
<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart

  String _getStatusText(RentalStatus status) {
    switch (status) {
      case RentalStatus.active:
        return 'Active';
      case RentalStatus.completed:
        return 'Completed';
      case RentalStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color _getStatusColor(RentalStatus status) {
    switch (status) {
      case RentalStatus.active:
        return const Color(0xFF2ECC71);
      case RentalStatus.completed:
        return const Color(0xFF95A5A6);
      case RentalStatus.cancelled:
        return const Color(0xFFE74C3C);
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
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
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B30),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
========
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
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

<<<<<<<< HEAD:lib/presentation/screens/rentals/my_rentals_screen.dart
// bottom nav handled by AppBottomNavBar
========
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
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/my_rentals_screen.dart
