import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/rentals_state/rentals_cubit.dart';
import '../../../../Bloc/rentals_state/rentals_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../../data/repos/api/reviews_repository_api.dart';
import 'rental_details_screen.dart';

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key});

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  @override
  void initState() {
    super.initState();
    print('\n📱 SCREEN: MyRentalsScreen.initState() - Loading rentals...');
    // Reload rentals when screen is displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RentalsCubit>().loadRentals();
    });
  }

  @override
  Widget build(BuildContext context) {
    print('📱 SCREEN: MyRentalsScreen.build() called');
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
          AppLocalizations.of(context)?.myRentals ?? 'My rentals',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<RentalsCubit, RentalsState>(
        builder: (context, state) {
          print(
              '📱 SCREEN: RentalsCubit state updated - Loading: ${state.isLoading}, Error: ${state.error}, Rentals count: ${state.rentals.length}');

          if (state.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            );
          }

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
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<RentalsCubit>().loadRentals(),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          final rentals = state.rentals;

          if (rentals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 80,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.24),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.noRentalsYet,
                    style: TextStyle(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.54),
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: rentals.length,
            itemBuilder: (context, index) {
              final rental = rentals[index];
              return _RentalCard(
                rental: rental,
                onCancel: () => _showCancelConfirmation(
                  context,
                  context.read<RentalsCubit>(),
                  rental.id,
                ),
              );
            },
          );
        },
      ),
      // FIX END
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
    );
  }

  void _showCancelConfirmation(
      BuildContext context, RentalsCubit cubit, String rentalId) {
    final dialogTheme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogTheme.colorScheme.surface,
        title: Text(
          'Cancel Rental?',
          style: TextStyle(color: dialogTheme.colorScheme.onSurface),
        ),
        content: Text(
          'Are you sure you want to cancel this rental? This action cannot be undone.',
          style: TextStyle(
              color: dialogTheme.colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              l10n?.cancel ?? 'Cancel',
              style: TextStyle(
                  color: dialogTheme.colorScheme.onSurface
                      .withValues(alpha: 0.54)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.cancelRental(rentalId);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Rental cancelled successfully'),
                  backgroundColor: const Color(0xFF2ECC71),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: dialogTheme.colorScheme.error,
            ),
            child: Text(l10n?.confirm ?? 'Confirm'),
          ),
        ],
      ),
    );
  }
}

// ... The rest of your _RentalCard, _StatusChip, etc. remain unchanged
class _RentalCard extends StatefulWidget {
  final Rental rental;
  final VoidCallback onCancel;

  const _RentalCard({
    required this.rental,
    required this.onCancel,
  });

  @override
  State<_RentalCard> createState() => _RentalCardState();
}

class _RentalCardState extends State<_RentalCard> {
  final ReviewsRepositoryApi _reviewsRepo = ReviewsRepositoryApi();
  Review? _existingReview;
  bool _isLoadingReview = false;

  @override
  void initState() {
    super.initState();
    if (widget.rental.status == RentalStatus.completed) {
      _loadExistingReview();
    }
  }

  Future<void> _loadExistingReview() async {
    setState(() => _isLoadingReview = true);
    try {
      final review = await _reviewsRepo.getUserReview(widget.rental.id);
      if (mounted) {
        setState(() {
          _existingReview = review;
          _isLoadingReview = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingReview = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Added safety check for l10n
    final l10n = AppLocalizations.of(context);

    final String title = widget.rental.title;
    final String imageUrl = widget.rental.imageAsset;
    final double price = widget.rental.price;
    final DateTime startDate = widget.rental.startDate;
    final DateTime endDate = widget.rental.endDate;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  color: theme.colorScheme.surfaceVariant,
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.24),
                      size: 64,
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _StatusChip(
                      status: widget.rental.statusText,
                      color:
                          widget.rental.statusColor ?? const Color(0xFF95A5A6),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: TextStyle(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.place,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${widget.rental.pickupLocation} → ${widget.rental.dropoffLocation}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${NumberFormat('#,###').format(price)} ${l10n?.dzd ?? 'DZD'}',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Conditional buttons based on rental status
                Row(
                  children: [
                    // View button - always shown
                    Expanded(
                      child: _ActionButton(
                        label: l10n?.view ?? 'View',
                        icon: Icons.visibility,
                        color: theme.colorScheme.onSurface,
                        textColor: theme.colorScheme.onSurface,
                        isOutlined: true,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => RentalDetailsScreen(
                                  rental: widget.rental, isViewOnly: true),
                            ),
                          );
                        },
                      ),
                    ),
                    // Leave/Edit Review button - only for completed rentals
                    if (widget.rental.status == RentalStatus.completed) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _isLoadingReview
                            ? const SizedBox(
                                height: 40,
                                child: Center(
                                  child: SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                ),
                              )
                            : _ActionButton(
                                label: _existingReview != null
                                    ? (l10n?.editReview ?? 'Edit Review')
                                    : (l10n?.leaveReview ?? 'Leave a Review'),
                                icon: Icons.rate_review,
                                color: theme.colorScheme.primary,
                                textColor: theme.colorScheme.onPrimary,
                                isOutlined: false,
                                onTap: () => _showReviewDialog(
                                  context,
                                  widget.rental,
                                  existingReview: _existingReview,
                                  onReviewSubmitted: _loadExistingReview,
                                ),
                              ),
                      ),
                    ],
                    // Modify button - only for pending_approval
                    if (widget.rental.status ==
                        RentalStatus.pendingApproval) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          label: l10n?.modify ?? 'Modify',
                          icon: Icons.edit,
                          color: theme.colorScheme.primary,
                          textColor: theme.colorScheme.onPrimary,
                          isOutlined: false,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => RentalDetailsScreen(
                                    rental: widget.rental,
                                    isViewOnly: false,
                                    startInEditMode: true),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    // Cancel button - for pending_approval and reserved
                    if (widget.rental.status == RentalStatus.pendingApproval ||
                        widget.rental.status == RentalStatus.reserved) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          label: l10n?.cancel ?? 'Cancel',
                          icon: Icons.cancel_outlined,
                          color: theme.colorScheme.error,
                          textColor: theme.colorScheme.onError,
                          isOutlined: false,
                          onTap: widget.onCancel,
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
}

class _StatusChip extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusChip({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color textColor;
  final bool isOutlined;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.textColor,
    required this.isOutlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color,
            width: isOutlined ? 1.5 : 0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 18),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Show review dialog for completed rentals
void _showReviewDialog(
  BuildContext context,
  Rental rental, {
  Review? existingReview,
  VoidCallback? onReviewSubmitted,
}) {
  showDialog(
    context: context,
    builder: (dialogContext) => _ReviewDialog(
      rental: rental,
      existingReview: existingReview,
      onReviewSubmitted: onReviewSubmitted,
    ),
  );
}

/// Review Dialog Widget
class _ReviewDialog extends StatefulWidget {
  final Rental rental;
  final Review? existingReview;
  final VoidCallback? onReviewSubmitted;

  const _ReviewDialog({
    required this.rental,
    this.existingReview,
    this.onReviewSubmitted,
  });

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  int? _rating;
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;
  final ReviewsRepositoryApi _reviewsRepo = ReviewsRepositoryApi();

  @override
  void initState() {
    super.initState();
    // Pre-fill data if editing
    if (widget.existingReview != null) {
      _rating = widget.existingReview!.rating;
      _commentController.text = widget.existingReview!.comment ?? '';
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final l10n = AppLocalizations.of(context);

    if (_rating == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n?.pleaseSelectRating ?? 'Please select a rating'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Check if editing or creating new review
      if (widget.existingReview != null) {
        // Update existing review
        await _reviewsRepo.updateReview(
          reviewId: widget.existingReview!.id,
          rating: _rating!,
          comment: _commentController.text.trim().isEmpty
              ? null
              : _commentController.text.trim(),
        );
      } else {
        // Create new review
        await _reviewsRepo.submitReview(
          rentalId: widget.rental.id,
          carId: widget.rental.carId,
          rating: _rating!,
          comment: _commentController.text.trim().isEmpty
              ? null
              : _commentController.text.trim(),
        );
      }

      if (!mounted) return;

      // Call the callback to refresh review data
      widget.onReviewSubmitted?.call();

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(l10n?.reviewSubmitted ?? 'Review submitted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit review: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              l10n?.reviewTitle ?? 'How was your experience?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.rental.title,
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),

            // Star Rating
            Text(
              l10n?.rating ?? 'Rating',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starValue = index + 1;
                return IconButton(
                  iconSize: 40,
                  icon: Icon(
                    _rating != null && starValue <= _rating!
                        ? Icons.star
                        : Icons.star_border,
                    color: _rating != null && starValue <= _rating!
                        ? Colors.amber
                        : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  onPressed: () {
                    setState(() => _rating = starValue);
                  },
                );
              }),
            ),
            const SizedBox(height: 24),

            // Comment TextField
            Text(
              l10n?.reviewComment ?? 'Comment (optional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n?.reviewComment ?? 'Comment (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n?.cancel ?? 'Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : Text(
                            l10n?.submitReview ?? 'Submit Review',
                            style:
                                TextStyle(color: theme.colorScheme.onPrimary),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
