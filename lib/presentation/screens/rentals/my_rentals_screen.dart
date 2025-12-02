import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'dart:convert';
import '../../../../domain/entities/rental.dart';
import '../../widgets/app_bottom_nav.dart';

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
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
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
      body: _rentals.isEmpty
          ? const Center(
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
    );
  }
}

class _RentalCard extends StatelessWidget {
  final Map<String, dynamic> carData;
  final VoidCallback onDelete;

  const _RentalCard({
    required this.carData,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF121216),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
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
                  color: const Color(0xFF1A1A1D),
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.white24,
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
                        style: const TextStyle(
                          color: Colors.white,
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
                    const Icon(Icons.calendar_today,
                        color: Colors.white54, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Route
                Row(
                  children: [
                    const Icon(Icons.place, color: Colors.white54, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Downtown → Airport',
                        style: const TextStyle(
                          color: Colors.white70,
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
                      style: const TextStyle(
                        color: Color(0xFF7A3BE6),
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
                        label: 'View',
                        icon: Icons.visibility,
                        color: Colors.white,
                        textColor: Colors.white,
                        isOutlined: true,
                        onTap: () {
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
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionButton(
                        label: 'Modify',
                        icon: Icons.edit,
                        color: const Color(0xFF7A3BE6),
                        textColor: Colors.white,
                        isOutlined: false,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Modify rental feature coming soon'),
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
                      color: const Color(0xFFFF3B30),
                      textColor: Colors.white,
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
