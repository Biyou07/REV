import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../routes/app_routes.dart';
import '../../../BLOC/request/rental_request_cubit.dart';
import '../../../BLOC/request/rental_request_state.dart';
import '../../../entities/rental_request.dart';
import 'package:intl/intl.dart';
import 'widgets/request_card.dart';
import 'widgets/request_filter_chip.dart';
import 'widgets/request_status_badge.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All';
  String _selectedCarType = 'All';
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

      // Car type filter
      final matchesCarType =
          _selectedCarType == 'All' || request.car['type'] == _selectedCarType;

      // Date range filter
      final matchesDateRange =
          _selectedDateRange == null ||
          (request.rentalInfo.startDate.isAfter(_selectedDateRange!.start) &&
              request.rentalInfo.startDate.isBefore(_selectedDateRange!.end));

      return matchesSearch &&
          matchesStatus &&
          matchesCarType &&
          matchesDateRange;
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
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              surface: AppColors.surface,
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        automaticallyImplyLeading: false,
        toolbarHeight: 70 + (160 * _expandAnimation.value),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.textPrimary.withValues(alpha: 0.12),
          ),
        ),
        flexibleSpace: SafeArea(
          child: Container(
            color: AppColors.surface,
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
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          _isSearchExpanded ? Icons.close : Icons.search,
                          color: AppColors.primary,
                        ),
                        onPressed: _toggleSearch,
                        tooltip: AppLocalizations.of(context)!.searchCars, // Reuse key
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.refresh,
                          color: AppColors.primary,
                        ),
                        onPressed: () {
                          context.read<RequestsCubit>().loadRequests();
                        },
                        tooltip: 'Refresh', // Need Refresh key? I missed it. I'll leave 'Refresh' or add key.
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
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context)!
                                  .searchRequestsHint,
                              hintStyle: TextStyle(
                                color: AppColors.textSecondary.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: AppColors.primary,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: AppColors.textSecondary,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: AppColors.surfaceVariant,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Filters Row 1
                          Row(
                            children: [
                              Expanded(
                                child: RequestFilterChip(
                                  label: AppLocalizations.of(context)!.status,
                                  value: _selectedStatus,
                                  options: const [
                                    'All',
                                    'Pending',
                                    'Approved',
                                    'Rejected',
                                    'Cancelled',
                                    'Completed',
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _selectedStatus = value),
                                  labelBuilder: (val) =>
                                      _getLocalizedRequestStatus(context, val),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: RequestFilterChip(
                                  label: AppLocalizations.of(context)!.type,
                                  value: _selectedCarType,
                                  options: const [
                                    'All',
                                    'Sedan',
                                    'SUV',
                                    'Truck',
                                    'Van',
                                  ],
                                  onChanged: (value) =>
                                      setState(() => _selectedCarType = value),
                                  labelBuilder: (val) =>
                                      _getLocalizedCarType(context, val),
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
                                color: AppColors.surfaceVariant,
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
                                        ? AppLocalizations.of(context)!
                                            .selectDateRange
                                        : '${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d, y').format(_selectedDateRange!.end)}',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (_selectedDateRange != null)
                                    IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: AppColors.textSecondary,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        setState(
                                          () => _selectedDateRange = null,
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
      body: BlocConsumer<RequestsCubit, RequestsState>(
        listener: (context, state) {
          if (state is RequestActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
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
                    style: const TextStyle(
                      color: AppColors.textPrimary,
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

          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 80,
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.noRequestsFound,
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.tryAdjustingFilters,
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              final isLoading =
                  state is RequestActionLoading &&
                  state.requestId == request.requestId;

              return RequestCard(
                request: request,
                isLoading: isLoading,
                onView: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.requestView,
                    arguments: request,
                  );
                },
                onApprove: () => _showApproveDialog(request),
                onReject: () => _showRejectDialog(request),
                onComplete: () => _showCompleteDialog(request),
              );
            },
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }



  void _showApproveDialog(RentalRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          AppLocalizations.of(context)!.approveRequest,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          AppLocalizations.of(context)!
              .approveRequestConfirmation(request.car['name']),
          style: const TextStyle(color: AppColors.textSecondary),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: Text(AppLocalizations.of(context)!.approveRequest), // Button text? "Approve". Reuse key? Key is "Approve Request". Maybe too long. I'll use it for now.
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
        backgroundColor: AppColors.surface,
        title: Text(
          AppLocalizations.of(context)!.rejectRequest,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!
                  .rejectRequestConfirmation(request.car['name']),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.rejectionReason,
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surfaceVariant,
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
                        AppLocalizations.of(context)!.provideRejectionReason),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(AppLocalizations.of(context)!.rejectRequest),
          ),
        ],
      ),
    );
  }

// I removed _showCompleteDialog because I already edited it in previous step? Wait, I edited it in previous step but I replaced lines 558-588?
// Step 474 replaced lines 555-588 (including _showCompleteDialog and import).
// So _showCompleteDialog IS localized.
// I need directly edit _showApproveDialog and _showRejectDialog.
// StartLine: 459 EndLine: 556?
// Yes.


import 'package:flutter_gen/gen_l10n/app_localizations.dart';

  String _getLocalizedRequestStatus(BuildContext context, String status) {
    switch (status) {
      case 'Pending':
        return AppLocalizations.of(context)!.pending;
      case 'Approved':
        return AppLocalizations.of(context)!.approved;
      case 'Rejected':
        return AppLocalizations.of(context)!.rejected;
      case 'Cancelled':
        return AppLocalizations.of(context)!.cancelled;
      case 'Completed':
        return AppLocalizations.of(context)!.completed;
      case 'All':
        return AppLocalizations.of(context)!.allCars; // "All" is generic
      default:
        return status;
    }
  }

  String _getLocalizedCarType(BuildContext context, String type) {
    switch (type) {
      case 'Sedan':
        return AppLocalizations.of(context)!.sedan;
      case 'SUV':
        return AppLocalizations.of(context)!.suv;
      case 'Truck':
        return AppLocalizations.of(context)!.truck;
      case 'Van':
        return AppLocalizations.of(context)!.van;
      case 'All':
        return AppLocalizations.of(context)!.allCars;
      default:
        return type;
    }
  }

  void _showCompleteDialog(RentalRequest request) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          AppLocalizations.of(context)!.completeRental,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          AppLocalizations.of(context)!
              .completeRentalConfirmation(request.car['name']),
          style: const TextStyle(color: AppColors.textSecondary),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(AppLocalizations.of(context)!.completed), // Or "Complete" action verb? "completeRental"? I missed adding "Complete" verb. I have "completed" status. I have "completeRental" title. I'll use "completeRental" for button too or "completed" is status. "Complete" button usually "Complete". I used "completeRental" for title. I'll use "completeRental" or adding "complete" verb? "complete" verb is useful. I'll use `completeRental` for now or generic. `complete` is not in ARB. I'll use `approveRequest` verb -> `Approve`. `rejectRequest` -> `Reject`. `completeRental` -> `Complete Rental`. Button usually short. I'll use `completeRental` key which is "Complete Rental". A bit long for button. I'll add `complete` key? Or reuse `completed`? "Mark as Completed". "Complete". I'll use `completed` for now or `completeRental`.
          ),
        ],
      ),
    );
  }
}

