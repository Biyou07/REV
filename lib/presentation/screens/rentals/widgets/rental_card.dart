import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/rental.dart';
import 'action_button.dart';
import 'status_chip.dart';

class RentalCard extends StatelessWidget {
  final Rental rental;
  final VoidCallback onDelete;

  const RentalCard({
    super.key,
    required this.rental,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String title = rental.title;
    final String imageUrl = rental.imageAsset;
    final double price = rental.price;
    final DateTime startDate = rental.startDate;
    final DateTime endDate = rental.endDate;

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
                    StatusChip(
                      status: rental.statusText,
                      color: rental.statusColor,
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
                        '${rental.pickupLocation} → ${rental.dropoffLocation}',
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
                      child: ActionButton(
                        label: 'View',
                        icon: Icons.visibility,
                        color: Colors.white,
                        textColor: Colors.white,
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
                      child: ActionButton(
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
                    ActionButton(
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

