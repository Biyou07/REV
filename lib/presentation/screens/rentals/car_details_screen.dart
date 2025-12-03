import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/rental.dart';
import '../../../../data/repositories/rental_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import './checkout.dart' ;

class CarDetailsScreen extends StatelessWidget {
  final Rental rental;
  final String heroTag;

  const CarDetailsScreen({
    super.key,
    required this.rental,
    this.heroTag = 'rental',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      body: CustomScrollView(
        slivers: [
          // Hero image with back button and favorite
          SliverToBoxAdapter(
            child: SizedBox(
              height: 300,
              child: Stack(
                children: [
                  Hero(
                    tag: '$heroTag-${rental.id}',
                    child: (rental.imageAsset.startsWith('http')
                        ? Image.network(
                            rental.imageAsset,
                            height: 300,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 300,
                                color: const Color(0xFF1A1A1D),
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.white54,
                                    size: 64,
                                  ),
                                ),
                              );
                            },
                          )
                        : Image.asset(
                            rental.imageAsset,
                            height: 300,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 300,
                                color: const Color(0xFF1A1A1D),
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.white54,
                                    size: 64,
                                  ),
                                ),
                              );
                            },
                          )),
                  ),
                  Positioned(
                    top: 50,
                    left: 20,
                    child: Material(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.of(context).pop(),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child:
                              Icon(Icons.arrow_back_ios, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 50,
                    right: 20,
                    child: Consumer<RentalProvider>(
                      builder: (context, provider, child) {
                        final isFavorite = provider.isFavorite(rental.id);
                        return Material(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => provider.toggleFavorite(rental.id),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Image indicators at the bottom of image
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 8,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 8,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Purple title bar
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              color: const Color(0xFF7A3BE6),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                rental.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Car specs grid - 2x2 layout
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border:
                          Border.all(color: const Color(0xFF7A3BE6), width: 1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildSpecItem(
                                icon: Icons.speed,
                                label: 'max speed',
                                value: '230 km/h',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: const Color(0xFF7A3BE6),
                            ),
                            Expanded(
                              child: _buildSpecItem(
                                icon: Icons.event_seat,
                                label: 'seating capacity',
                                value: '5 seats',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          height: 1,
                          color: const Color(0xFF7A3BE6),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildSpecItem(
                                icon: Icons.ac_unit,
                                label: 'air-conditioned',
                                value: 'yes',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: const Color(0xFF7A3BE6),
                            ),
                            Expanded(
                              child: _buildSpecItem(
                                icon: Icons.local_gas_station,
                                label: 'Gasoline',
                                value: '230 km/h',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Provider info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121216),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.car_rental,
                          color: Colors.white,
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rental.provider,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'rental provider',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${rental.rating} / 5.0',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.star,
                                  color: Color(0xFF7A3BE6),
                                  size: 16,
                                ),
                              ],
                            ),
                            const Text(
                              '12K views',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(
                      color: Color(0xFF7A3BE6),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'A modern and comfortable sedan equipped with air conditioning and a smooth automatic transmission. Perfect for city drives or long trips across Algeria. Reliable performance and excellent fuel efficiency make it ideal for daily rentals.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Price section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${rental.price.toStringAsFixed(2)} DA',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Taxes and fees included',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Continue button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        // Calculate base rate per day from total price
                        // Assuming the rental.price shown is for a default period
                        // We'll use it as a base rate, and checkout will recalculate based on selected dates
                        final baseRatePerDay = rental.price / 1.12; // Remove taxes to get base, then divide by default days
                        // Default to 3 days if we can't determine from dates
                        final defaultDays = rental.endDate.difference(rental.startDate).inDays;
                        final dailyRate = defaultDays > 0 ? baseRatePerDay / defaultDays : rental.price / 3;
                        
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(
                              carTitle: rental.title,
                              imageAsset: rental.imageAsset,
                              baseRatePerDay: dailyRate,
                              heroTag: '$heroTag-${rental.id}',
                              provider: rental.provider,
                              rating: rental.rating,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A3BE6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ),
        ],
      ),
      // Replace with global app bottom navigation
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildSpecItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
