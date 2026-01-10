import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import 'widgets/car_specs_widgets.dart';
import 'widgets/status_badge.dart';

class CarViewScreen extends StatelessWidget {
  final Map<String, dynamic> car;

  const CarViewScreen({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    final pricing = car['pricing'] as Map<String, dynamic>;
    final specs = car['specs'] as Map<String, dynamic>;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.carDetails,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.primary),
            onPressed: () {
              Navigator.pushNamed(context, '/car-edit', arguments: car);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image
            Container(
              height: 280,
              width: double.infinity,
              color: AppColors.surfaceVariant,
              child:
                  car['imageUrl'] != null &&
                      car['imageUrl'].toString().isNotEmpty
                  ? Image.network(
                      car['imageUrl'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.directions_car,
                          size: 100,
                          color: AppColors.textSecondary,
                        );
                      },
                    )
                  : const Icon(
                      Icons.directions_car,
                      size: 100,
                      color: AppColors.textSecondary,
                    ),
            ),

            // Car Basic Info
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          car['name'],
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CarStatusBadge(
                        status: car['status'],
                        isLarge: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Type, Year, ID
                  Row(
                    children: [
                      CarSpecWidgets.buildInfoChip(
                        icon: Icons.category_outlined,
                        label: car['type'],
                      ),
                      const SizedBox(width: 12),
                      CarSpecWidgets.buildInfoChip(
                        icon: Icons.calendar_today,
                        label: '${car['year']}',
                      ),
                      const SizedBox(width: 12),
                      CarSpecWidgets.buildInfoChip(
                        icon: Icons.tag,
                        label: 'ID: ${car['id']}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Price Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                         Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.rentalPrice,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppLocalizations.of(context)!.pricePerDay,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${pricing['pricePerDay']}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  Text(
                    AppLocalizations.of(context)!.description,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    car['description'] ??
                        AppLocalizations.of(context)!.noDescription,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Specifications
                   Text(
                    AppLocalizations.of(context)!.specifications,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CarSpecWidgets.buildSpecRow(
                    Icons.airline_seat_recline_normal,
                    AppLocalizations.of(context)!.seats,
                    '${specs['seats']} ${AppLocalizations.of(context)!.passengers}',
                  ),
                  CarSpecWidgets.buildSpecRow(
                    Icons.door_front_door,
                    AppLocalizations.of(context)!.doors,
                    '${specs['doors']} ${AppLocalizations.of(context)!.doors}',
                  ),
                  CarSpecWidgets.buildSpecRow(
                    Icons.settings,
                    AppLocalizations.of(context)!.transmission,
                    _getLocalizedTransmission(context, specs['transmission']),
                  ),
                  CarSpecWidgets.buildSpecRow(
                    Icons.local_gas_station,
                    AppLocalizations.of(context)!.fuel,
                    _getLocalizedFuel(context, specs['fuelType']),
                  ),
                  CarSpecWidgets.buildSpecRow(
                    Icons.ac_unit,
                    AppLocalizations.of(context)!.airConditioning,
                    specs['airConditioning']
                        ? AppLocalizations.of(context)!.available
                        : AppLocalizations.of(context)!.notAvailable,
                  ),
                  CarSpecWidgets.buildSpecRow(
                    Icons.location_on,
                    AppLocalizations.of(context)!.gps,
                    specs['gps']
                        ? AppLocalizations.of(context)!.available
                        : AppLocalizations.of(context)!.notAvailable,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bottom Navigation Bar
          AppBottomNavBar(currentIndex: 0),
        ],
      ),
    );
  }

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

  String _getLocalizedTransmission(BuildContext context, String value) {
    if (value == 'Automatic') return AppLocalizations.of(context)!.automatic;
    if (value == 'Manual') return AppLocalizations.of(context)!.manual;
    return value;
  }

  String _getLocalizedFuel(BuildContext context, String value) {
    if (value == 'Petrol') return AppLocalizations.of(context)!.petrol;
    if (value == 'Diesel') return AppLocalizations.of(context)!.diesel;
    if (value == 'Electric') return AppLocalizations.of(context)!.electric;
    if (value == 'Hybrid') return AppLocalizations.of(context)!.hybrid;
    return value;
  }
}

