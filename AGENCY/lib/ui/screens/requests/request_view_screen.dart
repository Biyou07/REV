import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 2,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Request Details',
            style: TextStyle(
              color: AppColors.textPrimary,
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
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 2,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Request Details',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: const Center(
          child: Text(
            'Failed to load request details',
            style: TextStyle(color: AppColors.textSecondary),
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
          'Request Details',
          style: TextStyle(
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
                _buildCarImage(),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(request.status),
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
                  // Request Info Section
                  _buildSectionTitle('Request Information'),
                  const SizedBox(height: 16),
                  _buildInfoCard([
                    _buildInfoRow('Request ID', request.requestId, Icons.tag),
                    _buildInfoRow(
                      'Created',
                      DateFormat('MMM d, y • HH:mm').format(request.createdAt),
                      Icons.access_time,
                    ),
                    _buildInfoRow(
                      'Last Updated',
                      DateFormat('MMM d, y • HH:mm').format(request.updatedAt),
                      Icons.update,
                    ),
                    if (request.rejectionReason != null)
                      _buildInfoRow(
                        'Rejection Reason',
                        request.rejectionReason!,
                        Icons.info_outline,
                        isHighlighted: true,
                      ),
                  ]),
                  const SizedBox(height: 24),

                  // Car Details Section
                  _buildSectionTitle('Car Details'),
                  const SizedBox(height: 16),
                  _buildInfoCard([
                    _buildInfoRow(
                      'Car Name',
                      request.car['name'] as String,
                      Icons.directions_car,
                    ),
                    ...request.car['year'] != null
                        ? [
                            _buildInfoRow(
                              'Year',
                              '${request.car['year']}',
                              Icons.calendar_today,
                            ),
                          ]
                        : [],
                    _buildInfoRow(
                      'Category',
                      request.car['type'] as String,
                      Icons.category,
                    ),
                    ...request.car['licensePlate'] != null
                        ? [
                            _buildInfoRow(
                              'License Plate',
                              request.car['licensePlate'] as String,
                              Icons.confirmation_number,
                            ),
                          ]
                        : [],
                  ]),
                  const SizedBox(height: 24),

                  // Location Details Section
                  _buildSectionTitle('Location Details'),
                  const SizedBox(height: 16),
                  _buildInfoCard([
                    _buildInfoRow(
                      'Pickup Location',
                      request.rentalInfo.pickupLocation,
                      Icons.location_on,
                    ),
                    _buildInfoRow(
                      'Dropoff Location',
                      request.rentalInfo.dropoffLocation,
                      Icons.flag,
                    ),
                  ]),
                  const SizedBox(height: 24),

                  // Pricing Summary Section
                  _buildSectionTitle('Pricing Summary'),
                  const SizedBox(height: 16),
                  _buildPricingCard(),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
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

  Widget _buildInfoRow(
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

  Widget _buildTimelineCard() {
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

  Widget _buildPricingCard() {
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
              const Text(
                'Price per Day',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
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
              const Text(
                'Number of Days',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              Text(
                '$days days',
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
              const Text(
                'Total Price',
                style: TextStyle(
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

  Color _getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return Colors.orange;
      case RequestStatus.approved:
        return Colors.blue;
      case RequestStatus.rejected:
        return AppColors.error;
      case RequestStatus.cancelled:
        return Colors.grey;
      case RequestStatus.completed:
        return Colors.green;
      case RequestStatus.active:
        return Colors.blue;
    }
  }

  Widget _buildCarImage() {
    final imageUrl = request.car['image'] as String?;

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        height: 250,
        color: AppColors.surfaceVariant,
        child: const Icon(
          Icons.directions_car,
          size: 80,
          color: AppColors.textSecondary,
        ),
      );
    }

    // Check if it's a base64 image
    if (imageUrl.startsWith('data:image')) {
      return Image.memory(
        Uri.parse(imageUrl).data!.contentAsBytes(),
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
      );
    }

    // Regular URL
    return Image.network(
      imageUrl,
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
    );
  }
}
