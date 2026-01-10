import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../entities/rental_request.dart';
import 'widgets/request_details_widgets.dart';
import 'widgets/request_status_badge.dart';

class RequestViewScreen extends StatelessWidget {
  final RentalRequest request;

  const RequestViewScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 2,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
        title: Text(
          AppLocalizations.of(context)!.requestDetails,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image with Status Badge
            Stack(
              children: [
                Image.network(
                  request.car['imageUrl'] as String,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 250,
                    color: AppColors.surfaceVariant,
                    child: const Icon(
                      Icons.directions_car,
                      size: 80,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: RequestStatusBadge(
                    status: request.status,
                    isLarge: true,
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Request Info Section
                  RequestSectionTitle(
                      title: AppLocalizations.of(context)!.requestInformation),
                  const SizedBox(height: 16),
                  RequestInfoCard(children: [
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.requestId,
                      value: request.requestId,
                      icon: Icons.tag,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.created,
                      value: DateFormat('MMM d, y • HH:mm')
                          .format(request.createdAt),
                      icon: Icons.access_time,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.lastUpdated,
                      value: DateFormat('MMM d, y • HH:mm')
                          .format(request.updatedAt),
                      icon: Icons.update,
                    ),
                    if (request.rejectionReason != null)
                      RequestInfoRow(
                        label: AppLocalizations.of(context)!.rejectionReason,
                        value: request.rejectionReason!,
                        icon: Icons.info_outline,
                        isHighlighted: true,
                      ),
                  ]),
                  const SizedBox(height: 24),

                  // Car Details Section
                  RequestSectionTitle(title: AppLocalizations.of(context)!.carDetails),
                  const SizedBox(height: 16),
                  RequestInfoCard(children: [
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.carName,
                      value: request.car['name'] as String,
                      icon: Icons.directions_car,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.year,
                      value: '${request.car['year']}',
                      icon: Icons.calendar_today,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.type,
                      value: _getLocalizedType(
                          context, request.car['type'] as String),
                      icon: Icons.category,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.transmission,
                      value: _getLocalizedTransmission(
                          context,
                          (request.car['specs'] as Map)['transmission']
                              as String),
                      icon: Icons.settings,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.fuel,
                      value: _getLocalizedFuel(context,
                          (request.car['specs'] as Map)['fuelType'] as String),
                      icon: Icons.local_gas_station,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.pricePerDay,
                      value:
                          '\$${(request.car['pricing'] as Map)['pricePerDay']}',
                      icon: Icons.attach_money,
                      isHighlighted: true,
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // Customer Details Section
                  RequestSectionTitle(
                      title: AppLocalizations.of(context)!.customerDetails),
                  const SizedBox(height: 16),
                  RequestInfoCard(children: [
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.name,
                      value: request.user.fullName,
                      icon: Icons.person,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.phone,
                      value: request.user.phone,
                      icon: Icons.phone,
                    ),
                    if (request.user.email != null)
                      RequestInfoRow(
                        label: AppLocalizations.of(context)!.email,
                        value: request.user.email!,
                        icon: Icons.email,
                      ),
                  ]),
                  const SizedBox(height: 24),

                  // Rental Timeline Section
                  RequestSectionTitle(
                      title: AppLocalizations.of(context)!.rentalTimeline),
                  const SizedBox(height: 16),
                  RequestTimelineCard(request: request),
                  const SizedBox(height: 24),

                  // Location Details Section
                  RequestSectionTitle(
                      title: AppLocalizations.of(context)!.locationDetails),
                  const SizedBox(height: 16),
                  RequestInfoCard(children: [
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.pickupLocation,
                      value: request.rentalInfo.pickupLocation,
                      icon: Icons.location_on,
                    ),
                    RequestInfoRow(
                      label: AppLocalizations.of(context)!.dropoffLocation,
                      value: request.rentalInfo.dropoffLocation,
                      icon: Icons.flag,
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // Pricing Summary Section
                  RequestSectionTitle(
                      title: AppLocalizations.of(context)!.pricingSummary),
                  const SizedBox(height: 16),
                  RequestPricingCard(request: request),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }


import 'package:flutter_gen/gen_l10n/app_localizations.dart';

  String _getLocalizedFuel(BuildContext context, String value) {
    if (value == 'Gasoline') return AppLocalizations.of(context)!.petrol;
    if (value == 'Petrol') return AppLocalizations.of(context)!.petrol;
    if (value == 'Diesel') return AppLocalizations.of(context)!.diesel;
    if (value == 'Electric') return AppLocalizations.of(context)!.electric;
    if (value == 'Hybrid') return AppLocalizations.of(context)!.hybrid;
    return value;
  }

  String _getLocalizedTransmission(BuildContext context, String value) {
    if (value == 'Automatic') return AppLocalizations.of(context)!.automatic;
    if (value == 'Manual') return AppLocalizations.of(context)!.manual;
    return value;
  }

  String _getLocalizedType(BuildContext context, String type) {
    switch (type) {
      case 'Sedan':
        return AppLocalizations.of(context)!.sedan;
      case 'SUV':
        return AppLocalizations.of(context)!.suv;
      case 'Truck':
        return AppLocalizations.of(context)!.truck;
      case 'Van':
        return AppLocalizations.of(context)!.van;
      default:
        return type;
    }
  }
}

