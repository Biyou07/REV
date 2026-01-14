import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../entities/rental_request.dart';
import '../../../BLOC/request/rental_request_cubit.dart';

class RequestViewScreen extends StatefulWidget {
  final String requestId;

  const RequestViewScreen({super.key, required this.requestId});

  @override
  State<RequestViewScreen> createState() => _RequestViewScreenState();
}

class _RequestViewScreenState extends State<RequestViewScreen> {
  RentalRequest? _detailedRequest;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetailedRequest();
  }

  Future<void> _loadDetailedRequest() async {
    final cubit = context.read<RequestsCubit>();
    final request = await cubit.getRentalById(widget.requestId);
    setState(() {
      _detailedRequest = request;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 2,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.requestDetails,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_detailedRequest == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 2,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.requestDetails,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Center(
          child: Text(
            AppLocalizations.of(context)!.failedToLoadRequest,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return _RequestViewContent(request: _detailedRequest!);
  }
}

class _RequestViewContent extends StatelessWidget {
  final RentalRequest request;

  const _RequestViewContent({required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 2,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.requestDetails,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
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
                _buildCarImage(context),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(context, request.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      request.status.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Information Section
                  _buildSectionTitle(
                    context,
                    AppLocalizations.of(context)!.customerInfo,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(context, [
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.fullName,
                      request.user.fullName,
                      Icons.person,
                    ),
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.phone,
                      request.user.phone,
                      Icons.phone,
                    ),
                    if (request.user.email != null)
                      _buildInfoRow(
                        context,
                        AppLocalizations.of(context)!.email,
                        request.user.email!,
                        Icons.email,
                      ),
                    if (request.user.licenseNumber != null)
                      _buildInfoRow(
                        context,
                        AppLocalizations.of(context)!.license,
                        request.user.licenseNumber!,
                        Icons.card_membership,
                      ),
                  ]),
                  const SizedBox(height: 24),

                  // Request Info Section
                  _buildSectionTitle(
                    context,
                    AppLocalizations.of(context)!.requestInformation,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(context, [
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.requestIdLabel,
                      request.requestId,
                      Icons.tag,
                    ),
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.created,
                      DateFormat('MMM d, y • HH:mm').format(request.createdAt),
                      Icons.access_time,
                    ),
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.lastUpdated,
                      DateFormat('MMM d, y • HH:mm').format(request.updatedAt),
                      Icons.update,
                    ),
                    if (request.rejectionReason != null)
                      _buildInfoRow(
                        context,
                        AppLocalizations.of(context)!.rejectionReason,
                        request.rejectionReason!,
                        Icons.info_outline,
                        isHighlighted: true,
                      ),
                  ]),
                  const SizedBox(height: 24),

                  // Car Details Section
                  _buildSectionTitle(
                    context,
                    AppLocalizations.of(context)!.carDetails,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(context, [
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.carName,
                      request.car['name'] as String,
                      Icons.directions_car,
                    ),
                    ...request.car['year'] != null
                        ? [
                            _buildInfoRow(
                              context,
                              AppLocalizations.of(context)!.year,
                              '${request.car['year']}',
                              Icons.calendar_today,
                            ),
                          ]
                        : [],
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.categoryType,
                      request.car['type'] as String,
                      Icons.category,
                    ),
                    ...request.car['licensePlate'] != null
                        ? [
                            _buildInfoRow(
                              context,
                              AppLocalizations.of(context)!.licensePlate,
                              request.car['licensePlate'] as String,
                              Icons.confirmation_number,
                            ),
                          ]
                        : [],
                  ]),
                  const SizedBox(height: 24),

                  // Location Details Section
                  _buildSectionTitle(
                    context,
                    AppLocalizations.of(context)!.locationDetails,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(context, [
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.pickupLocation,
                      request.rentalInfo.pickupLocation,
                      Icons.location_on,
                    ),
                    _buildInfoRow(
                      context,
                      AppLocalizations.of(context)!.returnLocation,
                      request.rentalInfo.dropoffLocation,
                      Icons.flag,
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // Pricing Summary Section
                  _buildSectionTitle(
                    context,
                    AppLocalizations.of(context)!.pricingSummary,
                  ),
                  const SizedBox(height: 16),
                  _buildPricingCard(context),
                  const SizedBox(height: 32),
                  // (Button moved to preview card) — no inline action here
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                color: Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant.withOpacity(0.1),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool isHighlighted = false,
  }) {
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
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: isHighlighted
                        ? AppColors.primary
                        : Theme.of(context).colorScheme.onSurface,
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

  Widget _buildTimelineCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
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
            context,
            'Start Date',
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
            context,
            'Duration',
            '${request.rentalInfo.durationDays} days',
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
            context,
            'End Date',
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
    BuildContext context,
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
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                date,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (showTime && time.isNotEmpty)
                Text(
                  time,
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPricingCard(BuildContext context) {
    final days = request.rentalInfo.durationDays;
    final total = request.rentalInfo.totalPrice;
    final pricePerDay = days > 0 ? (total / days).round() : 0;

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
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
              Text(
                _formatCurrency(context, pricePerDay),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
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
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
              Text(
                '$days ${AppLocalizations.of(context)!.days}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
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
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                _formatCurrency(context, total),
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

  Color _getStatusColor(BuildContext context, RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppColors.statusPending;
      case RequestStatus.approved:
      case RequestStatus.reserved:
        return AppColors.statusReserved;
      case RequestStatus.active:
      case RequestStatus.rented:
        return AppColors.statusRented;
      case RequestStatus.rejected:
        return AppColors.statusRejected;
      case RequestStatus.cancelled:
        return AppColors.statusCancelled;
      case RequestStatus.completed:
        return AppColors.statusCompleted;
    }
  }

  String _formatCurrency(BuildContext context, num price) {
    final priceStr = price.toStringAsFixed(0);
    return '$priceStr ${AppLocalizations.of(context)!.dzd}';
  }

  Widget _buildCarImage(BuildContext context) {
    // Resolve possible image sources from the `car` map
    String? resolveImage() {
      try {
        final dynamic img =
            request.car['image'] ??
            request.car['imageUrl'] ??
            request.car['car_image'];
        if (img is String && img.isNotEmpty) return img;

        // Check for images list under several possible keys
        final imgs = request.car['images'] ?? request.car['car_images'];
        if (imgs is List && imgs.isNotEmpty) {
          // item might be a Map with keys 'image_url' or 'imageUrl' or 'url'
          final first = imgs.firstWhere((e) => e != null, orElse: () => null);
          if (first is Map) {
            return (first['image_url'] ??
                    first['imageUrl'] ??
                    first['url'] ??
                    first['image'])
                ?.toString();
          } else if (first is String) {
            return first;
          }
        }
      } catch (_) {
        // fallthrough
      }
      return null;
    }

    final imageUrl = resolveImage();

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        height: 250,
        color: Theme.of(context).colorScheme.surfaceVariant,
        child: Icon(
          Icons.directions_car,
          size: 80,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }

    // Check if it's a base64 image
    if (imageUrl.startsWith('data:image')) {
      try {
        final data = Uri.parse(imageUrl).data;
        if (data != null) {
          return Image.memory(
            data.contentAsBytes(),
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 250,
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: Icon(
                Icons.directions_car,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
      } catch (_) {}
    }

    // Regular URL
    return Image.network(
      imageUrl,
      height: 250,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: 250,
        color: Theme.of(context).colorScheme.surfaceVariant,
        child: Icon(
          Icons.directions_car,
          size: 80,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
