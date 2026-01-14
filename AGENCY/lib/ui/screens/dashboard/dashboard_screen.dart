import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../BLOC/dashboard/dashboard_cubit.dart';
import '../../../BLOC/dashboard/dashboard_state.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final int _currentBottomNavIndex = 1; // Dashboard is index 1

  @override
  void initState() {
    super.initState();
    // Refresh stats when screen is opened
    context.read<DashboardCubit>().fetchStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.dashboard,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined,
                color: Theme.of(context).colorScheme.onSurface),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                    const Icon(Icons.error_outline,
                      color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.errorLoadingStats,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    state.message,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<DashboardCubit>().fetchStats(),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                  ],
              ),
            );
          }

          if (state is DashboardLoaded) {
            final kpiData = _buildKpiList(state.stats);
            final activities = (state.stats['activities'] as List?) ?? [];
            return RefreshIndicator(
              onRefresh: () => context.read<DashboardCubit>().fetchStats(),
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // KPI Section
                    _buildSectionTitle(AppLocalizations.of(context)!.overview),
                    const SizedBox(height: 16),
                    _buildKPIGrid(kpiData),
                    const SizedBox(height: 32),

                    // Recent Activity Section
                    _buildSectionTitle(AppLocalizations.of(context)!.recentActivity),
                    const SizedBox(height: 16),
                    _buildActivityLog(activities),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentBottomNavIndex,
      ),
    );
  }

  List<Map<String, dynamic>> _buildKpiList(Map<String, dynamic> stats) {
    final cars = stats['cars'] ?? {};
    final rentals = stats['rentals'] ?? {};
    final reviews = stats['reviews'] ?? {};

    final l10n = AppLocalizations.of(context)!;

    return [
      {
        'title': l10n.totalCars,
        'value': '${cars['total'] ?? 0}',
        'icon': Icons.directions_car,
        'color': Colors.blue,
      },
      {
        'title': l10n.carsAvailable,
        'value': '${cars['available'] ?? 0}',
        'icon': Icons.check_circle_outline,
        'color': Colors.green,
      },
      {
        'title': l10n.carsRented,
        'value': '${cars['rented'] ?? 0}',
        'icon': Icons.key,
        'color': Colors.orange,
      },
      {
        'title': l10n.carsReserved,
        'value': '${cars['reserved'] ?? 0}',
        'icon': Icons.bookmark_border,
        'color': Colors.indigo,
      },
      {
        'title': l10n.pendingApprovals,
        'value': '${rentals['pending'] ?? 0}',
        'icon': Icons.pending_actions,
        'color': Colors.amber,
        'alert': (rentals['pending'] ?? 0) > 0,
      },
      {
        'title': l10n.activeRentals,
        'value': '${rentals['active'] ?? 0}',
        'icon': Icons.timeline,
        'color': Colors.teal,
      },
      {
        'title': l10n.overdueRentals,
        'value': '${rentals['overdue'] ?? 0}',
        'icon': Icons.warning_amber_rounded,
        'color': Colors.red,
        'alert': (rentals['overdue'] ?? 0) > 0,
      },
      {
        'title': l10n.revenue,
        'value': NumberFormat.compact().format(rentals['revenue'] ?? 0),
        'subtitle': l10n.dzd,
        'icon': Icons.attach_money,
        'color': Colors.purple,
      },
      {
        'title': l10n.avgRating,
        'value': (reviews['rating'] ?? 0.0).toStringAsFixed(1),
        'icon': Icons.star,
        'color': Colors.yellow.shade700,
      },
      {
        'title': l10n.reviewsCount,
        'value': '${reviews['count'] ?? 0}',
        'icon': Icons.rate_review_outlined,
        'color': Colors.blueGrey,
      },
    ];
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildKPIGrid(List<Map<String, dynamic>> kpiData) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 cards per row
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: kpiData.length,
      itemBuilder: (context, index) {
        return _buildKPICard(kpiData[index]);
      },
    );
  }

  Widget _buildKPICard(Map<String, dynamic> data) {
    final bool isAlert = data['alert'] == true;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAlert
              ? Colors.red.withOpacity(0.3)
              : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                data['icon'],
                color: data['color'],
                size: 28,
              ),
              if (isAlert)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '!',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    data['value'],
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (data['subtitle'] != null) ...[
                    const SizedBox(width: 4),
                    Text(
                      data['subtitle'],
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ]
                ],
              ),
              const SizedBox(height: 4),
              Text(
                data['title'],
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLog(List<dynamic> activities) {
    if (activities.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.1),
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.history,
                color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3), size: 48),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noRecentActivity,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.1),
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.1),
        ),
        itemBuilder: (context, index) {
          final log = activities[index];
          final String action = log['action'] ?? 'Unknown Action';
          final String? carInfo = log['car'];
          final String user = log['user'] ?? 'User';
          final DateTime timestamp = DateTime.parse(log['timestamp']);

          return ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: _getLogColor(action).withOpacity(0.1),
              child: Icon(
                _getLogIcon(action),
                color: _getLogColor(action),
                size: 20,
              ),
            ),
            title: Text(
              _getLocalizedAction(context, action),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '$user ${carInfo != null ? '• $carInfo' : ''}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                Text(
                  log['details'] ?? '',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            trailing: Text(
              _formatTimestamp(context, timestamp),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getLogColor(String action) {
    if (action.contains('REQUESTED')) return AppColors.primary;
    if (action.contains('APPROVED')) return Colors.green;
    if (action.contains('ACTIVATED')) return Colors.teal;
    if (action.contains('COMPLETED')) return Colors.blue;
    if (action.contains('CANCELLED')) return Colors.grey;
    if (action.contains('MODIFIED')) return Colors.orange;
    if (action.contains('REJECTED')) return Colors.red;
    if (action.contains('OVERDUE')) return Colors.red;
    if (action.contains('REVIEWED')) return Colors.yellow.shade800;
    return AppColors.primary;
  }

  IconData _getLogIcon(String action) {
    if (action.contains('REQUESTED')) return Icons.add_shopping_cart;
    if (action.contains('APPROVED')) return Icons.check_circle_outline;
    if (action.contains('ACTIVATED')) return Icons.key;
    if (action.contains('COMPLETED')) return Icons.flag_outlined;
    if (action.contains('CANCELLED')) return Icons.cancel_outlined;
    if (action.contains('MODIFIED')) return Icons.edit_calendar_outlined;
    if (action.contains('REJECTED')) return Icons.block;
    if (action.contains('OVERDUE')) return Icons.warning_amber_rounded;
    if (action.contains('REVIEWED')) return Icons.star_rate_rounded;
    return Icons.info_outline;
  }

  String _getLocalizedAction(BuildContext context, String action) {
    final l10n = AppLocalizations.of(context)!;
    if (action.contains('REQUESTED')) return l10n.rentalRequested;
    if (action.contains('APPROVED')) return l10n.rentalApproved;
    if (action.contains('ACTIVATED')) return l10n.rentalActivated;
    if (action.contains('COMPLETED')) return l10n.rentalCompleted;
    if (action.contains('CANCELLED')) return l10n.rentalCancelled;
    if (action.contains('MODIFIED')) return l10n.rentalModified;
    if (action.contains('REJECTED')) return l10n.rentalRejected;
    if (action.contains('OVERDUE')) return l10n.rentalOverdue;
    if (action.contains('REVIEWED')) return l10n.carReviewed;
    return action;
  }

  String _formatTimestamp(BuildContext context, DateTime timestamp) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return l10n.ago(difference.inMinutes.toString(), l10n.minutesUnit);
    } else if (difference.inHours < 24) {
      return l10n.ago(difference.inHours.toString(), l10n.hoursUnit);
    } else {
      return DateFormat('MMM d').format(timestamp);
    }
  }
}
