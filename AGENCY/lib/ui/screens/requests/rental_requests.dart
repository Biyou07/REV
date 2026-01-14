import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../routes/app_routes.dart';
import '../../../BLOC/request/rental_request_cubit.dart';
import '../../../BLOC/request/rental_request_state.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../entities/rental_request.dart';
import 'package:intl/intl.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All';
  DateTimeRange? _selectedDateRange;

  bool _isSearchExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    // Load requests on init
    context.read<RequestsCubit>().loadRequests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchExpanded = !_isSearchExpanded;
      if (_isSearchExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _searchController.clear();
      }
    });
  }

  List<RentalRequest> _filterRequests(List<RentalRequest> requests) {
    return requests.where((request) {
      // Search filter
      final searchQuery = _searchController.text.toLowerCase();
      final matchesSearch =
          searchQuery.isEmpty ||
          request.car['name'].toString().toLowerCase().contains(searchQuery) ||
          request.user.fullName.toLowerCase().contains(searchQuery);

      // Status filter
      final matchesStatus =
          _selectedStatus == 'All' ||
          request.status.displayName == _selectedStatus;

      // Date range filter
      final matchesDateRange =
          _selectedDateRange == null ||
          (request.rentalInfo.startDate.isAfter(_selectedDateRange!.start) &&
              request.rentalInfo.startDate.isBefore(_selectedDateRange!.end));

      return matchesSearch && matchesStatus && matchesDateRange;
    }).toList();
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              surface: Theme.of(context).colorScheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDateRange = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(_isSearchExpanded ? 300 : 70),
        child: AnimatedBuilder(
          animation: _expandAnimation,
          builder: (context, child) {
            return AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              shadowColor: Colors.transparent,
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              automaticallyImplyLeading: false,
              toolbarHeight: 70 + (220 * _expandAnimation.value),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  height: 1,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.12),
                ),
              ),
              flexibleSpace: SafeArea(
                child: Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        // Top Bar
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(context)!.rentalRequests,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: Icon(
                                  _isSearchExpanded
                                      ? Icons.close
                                      : Icons.search,
                                  color: AppColors.primary,
                                ),
                                onPressed: _toggleSearch,
                                tooltip: 'Search',
                              ),
                            ],
                          ),
                        ),

                        // Expandable Search and Filter Section
                        if (_expandAnimation.value > 0)
                          Opacity(
                            opacity: _expandAnimation.value,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Column(
                                children: [
                                  // Search Field
                                  TextField(
                                    controller: _searchController,
                                    onChanged: (_) => setState(() {}),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: AppLocalizations.of(
                                        context,
                                      )!.searchRequestsHint,
                                      hintStyle: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withOpacity(0.7),
                                      ),
                                      // Swapped icons as requested
                                      suffixIcon: const Icon(
                                        Icons.search,
                                        color: AppColors.primary,
                                      ),
                                      prefixIcon:
                                          _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.clear,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                setState(() {});
                                              },
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: Theme.of(
                                        context,
                                      ).colorScheme.surfaceVariant,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Filters Row
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFilterChip(
                                          label: AppLocalizations.of(
                                            context,
                                          )!.status,
                                          value: _selectedStatus,
                                          options: const [
                                            'All',
                                            'Pending',
                                            'Approved',
                                            'Reserved',
                                            'Rejected',
                                            'Cancelled',
                                            'Completed',
                                          ],
                                          onChanged: (value) => setState(
                                            () => _selectedStatus = value,
                                          ),
                                          localizedOptionBuilder: (opt) => opt,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Date Range Filter
                                  InkWell(
                                    onTap: _selectDateRange,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.surfaceVariant,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.date_range,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            _selectedDateRange == null
                                                ? AppLocalizations.of(
                                                    context,
                                                  )!.selectDateRange
                                                : '${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d, y').format(_selectedDateRange!.end)}',
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                            ),
                                          ),
                                          const Spacer(),
                                          if (_selectedDateRange != null)
                                            IconButton(
                                              icon: Icon(
                                                Icons.clear,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                                size: 20,
                                              ),
                                              onPressed: () {
                                                setState(
                                                  () =>
                                                      _selectedDateRange = null,
                                                );
                                              },
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ); // End AppBar
          },
        ),
      ), // End PreferredSize
      body: BlocConsumer<RequestsCubit, RequestsState>(
        listener: (context, state) {
          if (state is RequestActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is RequestActionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is RequestsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          } else if (state is RequestsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<RequestsCubit>().loadRequests();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          List<RentalRequest> requests = [];
          if (state is RequestsLoaded) {
            requests = _filterRequests(state.requests);
          } else if (state is RequestActionLoading) {
            requests = _filterRequests(state.requests);
          } else if (state is RequestActionSuccess) {
            requests = _filterRequests(state.requests);
          } else if (state is RequestActionError) {
            requests = _filterRequests(state.requests);
          }

          return RefreshIndicator(
            onRefresh: () => context.read<RequestsCubit>().loadRequests(),
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (requests.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 80,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)!.noRequestsFound,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant.withOpacity(0.7),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context)!.tryAdjustFilters,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final request = requests[index];
                        final isLoading =
                            state is RequestActionLoading &&
                            state.requestId == request.requestId;

                        return _buildRequestCard(request, isLoading);
                      }, childCount: requests.length),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildRequestCard(RentalRequest request, bool isLoading) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Car Image and Status Badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Builder(
                  builder: (context) {
                    String? resolveImage() {
                      try {
                        final dynamic primary =
                            request.car['image'] ??
                            request.car['imageUrl'] ??
                            request.car['car_image'];
                        if (primary is String && primary.isNotEmpty)
                          return primary;

                        // try images list
                        final imgs =
                            request.car['images'] ?? request.car['car_images'];
                        if (imgs is List && imgs.isNotEmpty) {
                          // prefer entry where a main flag exists
                          Map? mainEntry;
                          for (final e in imgs) {
                            if (e is Map) {
                              if ((e['is_main'] == true) ||
                                  (e['isMain'] == true) ||
                                  (e['main'] == true) ||
                                  (e['main_image'] == true) ||
                                  (e['is_main_image'] == true)) {
                                mainEntry = e;
                                break;
                              }
                            }
                          }
                          mainEntry ??=
                              imgs.firstWhere(
                                    (e) => e != null,
                                    orElse: () => null,
                                  )
                                  as Map?;
                          if (mainEntry != null) {
                            return (mainEntry['image_url'] ??
                                    mainEntry['imageUrl'] ??
                                    mainEntry['url'] ??
                                    mainEntry['image'])
                                ?.toString();
                          }
                        }
                      } catch (_) {}
                      return null;
                    }

                    final img = resolveImage();
                    if (img == null || img.isEmpty) {
                      return Container(
                        height: 180,
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(AppLocalizations.of(context)!.confirmAndRent),
                          ],
                        ),
                      );
                    }

                    if (img.startsWith('data:image')) {
                      try {
                        final data = Uri.parse(img).data;
                        if (data != null) {
                          return Image.memory(
                            data.contentAsBytes(),
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          );
                        }
                      } catch (_) {}
                    }

                    return Image.network(
                      img,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 180,
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        child: Icon(
                          Icons.directions_car,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    request.status.displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Car Name
                Text(
                  (request.car['name'] ?? request.car['model'])?.toString() ??
                      'Unknown Car',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // User Info
                Row(
                  children: [
                    const Icon(
                      Icons.person,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      request.user.fullName,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Rental Duration
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${DateFormat('MMM d').format(request.rentalInfo.startDate)} - ${DateFormat('MMM d, y').format(request.rentalInfo.endDate)}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${request.rentalInfo.durationDays} ${AppLocalizations.of(context)!.days}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Total Price
                Row(
                  children: [
                    const Icon(
                      Icons.attach_money,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatCurrency(context, request.rentalInfo.totalPrice),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Actions Row
                if (isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.requestView,
                              arguments: request.requestId,
                            );
                          },
                          icon: const Icon(Icons.visibility, size: 16),
                          label: Text(AppLocalizations.of(context)!.view),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                      // If reservation already approved/reserved, allow confirming rental directly from the preview card
                      if (request.status == RequestStatus.reserved) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showRentDialog(request),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              children: const [
                                Icon(Icons.check_circle, size: 16),
                                SizedBox(width: 8),
                                Text('Confirm & Rent'),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (request.status.canApprove) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showApproveDialog(request),
                            icon: const Icon(Icons.check, size: 16),
                            label: Text(AppLocalizations.of(context)!.approve),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showRejectDialog(request),
                            icon: const Icon(Icons.close, size: 16),
                            label: Text(AppLocalizations.of(context)!.reject),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ] else if (request.status.canComplete) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () => _showCompleteDialog(request),
                            icon: const Icon(Icons.check_circle, size: 16),
                            label: Text(AppLocalizations.of(context)!.complete),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required List<String> options,
    required Function(String) onChanged,
    String Function(String)? localizedOptionBuilder,
  }) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                '$label: ${localizedOptionBuilder?.call(value) ?? value}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_drop_down,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
      ),
      itemBuilder: (context) => options
          .map(
            (option) => PopupMenuItem(
              value: option,
              child: Text(
                localizedOptionBuilder?.call(option) ?? option,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Color _getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppColors.statusPending;
      case RequestStatus.approved:
      case RequestStatus.reserved:
        return AppColors.statusReserved;
      case RequestStatus.rejected:
        return AppColors.statusRejected;
      case RequestStatus.cancelled:
        return AppColors.statusCancelled;
      case RequestStatus.completed:
        return AppColors.statusCompleted;
      case RequestStatus.active:
      case RequestStatus.rented:
        return AppColors.statusRented;
    }
  }

  String _formatCurrency(BuildContext context, num price) {
    final priceStr = price.toStringAsFixed(0);
    return '$priceStr ${AppLocalizations.of(context)!.dzd}';
  }

  void _showApproveDialog(RentalRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          AppLocalizations.of(context)!.approveRequest,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          AppLocalizations.of(context)!.approveRequestConfirm(
            (request.car['name'] ?? request.car['brand'] ?? '').toString(),
          ),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<RequestsCubit>().approveRequest(request.requestId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(AppLocalizations.of(context)!.approve),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(RentalRequest request) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          AppLocalizations.of(context)!.rejectRequest,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.rejectRequestConfirm(
                (request.car['name'] ?? request.car['brand'] ?? '').toString(),
              ),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.rejectionReason,
                labelStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)!.rejectionReasonRequired,
                    ),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext);
              context.read<RequestsCubit>().rejectRequest(
                request.requestId,
                reason,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(AppLocalizations.of(context)!.reject),
          ),
        ],
      ),
    );
  }

  void _showCompleteDialog(RentalRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          AppLocalizations.of(context)!.completeRental,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          AppLocalizations.of(context)!.completeRentalConfirm(
            (request.car['name'] ?? request.car['brand'] ?? '').toString(),
          ),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<RequestsCubit>().completeRequest(request.requestId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(AppLocalizations.of(context)!.complete),
          ),
        ],
      ),
    );
  }

  void _showRentDialog(RentalRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          AppLocalizations.of(context)!.approveRequest,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          AppLocalizations.of(context)!.approveRequestConfirm(
            (request.car['name'] ?? request.car['brand'] ?? '').toString(),
          ),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<RequestsCubit>().rentRequest(request.requestId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 16, color: Colors.white),
                const SizedBox(width: 8),
                Text(AppLocalizations.of(context)!.confirmAndRent),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
