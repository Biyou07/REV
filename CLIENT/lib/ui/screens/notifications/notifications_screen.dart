import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Bloc/notifications_state/notifications_cubit.dart';
import '../../../Bloc/notifications_state/notifications_state.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repos/rentals/rentals_repository_impl.dart';
import '../../../data/services/session_service.dart';
import '../../../core/constants/constants.dart';
import '../rentals/screens/rental_details_screen.dart';
import '../../shared_widgets/app_bottom_nav.dart';
import '../../../generated/l10n/app_localizations.dart';

/// Notifications Screen
/// Displays all notifications with options to mark as read, delete, and navigate to related rentals
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.notifications,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Mark all as read button
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state.hasUnreadNotifications && !state.isMarkingAsRead) {
                return TextButton(
                  onPressed: () {
                    context.read<NotificationsCubit>().markAllAsRead();
                  },
                  child: Text(
                    AppLocalizations.of(context)!.markAllRead,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 14,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // Clear all button
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state.hasNotifications && !state.isDeleting) {
                return IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.onSurface,
                  ),
                  onPressed: () {
                    _showDeleteAllDialog(context);
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          // Loading state
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state
          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.error!,
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<NotificationsCubit>().loadNotifications();
                    },
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          // Empty state (make pull-to-refresh visible)
          if (!state.hasNotifications) {
            return RefreshIndicator(
              onRefresh: () async {
                await context.read<NotificationsCubit>().loadNotifications();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height:
                      MediaQuery.of(context).size.height - kToolbarHeight - 100,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_none,
                          size: 64,
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)!.noNotifications,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context)!.youreAllCaughtUp,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          // Notifications list
          return RefreshIndicator(
            onRefresh: () async {
              await context.read<NotificationsCubit>().loadNotifications();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.notifications.length,
              itemBuilder: (context, index) {
                final notification = state.notifications[index];
                return _NotificationTile(
                  notification: notification,
                  onTap: () => _handleNotificationTap(context, notification),
                  onMarkAsRead: () {
                    if (!notification.isRead) {
                      context
                          .read<NotificationsCubit>()
                          .markAsRead(notification.id);
                    }
                  },
                  onDelete: () {
                    _showDeleteDialog(context, notification);
                  },
                );
              },
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }

  /// Handle notification tap - navigate to rental details if related_entity_id exists
  Future<void> _handleNotificationTap(
    BuildContext context,
    NotificationModel notification,
  ) async {
    // Mark as read if unread
    if (!notification.isRead) {
      context.read<NotificationsCubit>().markAsRead(notification.id);
    }

    // Navigate to rental details if related_entity_id exists
    if (notification.relatedEntityId != null) {
      try {
        // Fetch rental details
        final repository = RentalsRepositoryImpl(
          baseUrl: AppConstants.backendBaseUrl,
          sessionService: SessionService(),
        );
        final userId = SessionService.getCurrentUserIdAsInt();
        if (userId != null) {
          final rentals = await repository.getRentals(userId);
          // Find rental by UUID string (related_entity_id)
          final rental = rentals.firstWhere(
            (r) => r.id == notification.relatedEntityId,
            orElse: () {
              // If not found, try to find by any rental (fallback)
              if (rentals.isNotEmpty) {
                return rentals.first;
              }
              throw Exception('Rental not found');
            },
          );

          if (context.mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => RentalDetailsScreen(
                  rental: rental,
                  isViewOnly: true,
                ),
              ),
            );
          }
        }
      } catch (e) {
        // Show error snackbar if navigation fails
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load rental details: ${e.toString()}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  /// Show delete confirmation dialog for single notification
  void _showDeleteDialog(BuildContext context, NotificationModel notification) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title:
            Text(AppLocalizations.of(dialogContext)!.deleteNotificationTitle),
        content:
            Text(AppLocalizations.of(dialogContext)!.deleteNotificationConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context
                  .read<NotificationsCubit>()
                  .deleteNotification(notification.id);
            },
            child: Text(
              AppLocalizations.of(dialogContext)!.delete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  /// Show delete all confirmation dialog
  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
            AppLocalizations.of(dialogContext)!.clearAllNotificationsTitle),
        content: Text(
            AppLocalizations.of(dialogContext)!.clearAllNotificationsConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<NotificationsCubit>().deleteAllNotifications();
            },
            child: Text(
              AppLocalizations.of(dialogContext)!.clearAllNotificationsTitle,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Notification Tile Widget
/// Displays a single notification with swipe actions
class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onMarkAsRead;
  final VoidCallback onDelete;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: theme.colorScheme.error,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isUnread
                ? theme.colorScheme.primary.withOpacity(0.1)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.onSurface.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unread indicator dot
              if (isUnread)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6, right: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 20),
              // Notification content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      notification.title,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight:
                            isUnread ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Message
                    Text(
                      notification.message,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Date and actions
                    Row(
                      children: [
                        // Date
                        Text(
                          notification.formattedDate,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        // Mark as read button (only for unread)
                        if (isUnread)
                          TextButton(
                            onPressed: onMarkAsRead,
                            style: TextButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.markRead,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        // Delete button
                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                          onPressed: onDelete,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
