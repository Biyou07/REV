import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
<<<<<<<< HEAD:lib/presentation/screens/rentals/checkout.dart
import '../../../../domain/entities/rental.dart';
import '../../../../data/repositories/rental_provider.dart';
========
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../data/services/session_service.dart';
>>>>>>>> origin/dev:CLIENT/lib/ui/screens/rentals/screens/checkout.dart

class CheckoutScreen extends StatefulWidget {
  final String? carTitle;
  final String? imageAsset;
  final double? baseRatePerDay;
  final String heroTag;
  final String provider;
  final double rating;
  final int carId; // Car ID for rental creation

  const CheckoutScreen({
    super.key,
    this.carTitle,
    this.imageAsset,
    this.baseRatePerDay,
    this.heroTag = 'car',
    this.provider = 'Provider',
    this.rating = 0.0,
    required this.carId,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DateTime? _pickupDate;
  DateTime? _returnDate;
  String? _pickupLocation;
  String? _returnLocation;
  bool _isProcessing = false;

  final List<String> _locations = [
    'Algiers Airport',
    'Oran City Center',
    'Constantine Downtown',
    'Annaba Marina',
    'Tlemcen Station',
    'Bejaia Port',
    'Setif Center',
    'Mostaganem Beach',
  ];

  int get _numberOfDays {
    if (_pickupDate == null || _returnDate == null) return 0;
    return _returnDate!.difference(_pickupDate!).inDays;
  }

  double get _subtotal {
    return (widget.baseRatePerDay ?? 0.0) * _numberOfDays;
  }

  double get _taxesAndFees {
    return _subtotal * 0.12;
  }

  double get _totalPrice {
    return _subtotal + _taxesAndFees;
  }

  bool get _isFormValid {
    return _pickupDate != null &&
        _returnDate != null &&
        _pickupLocation != null &&
        _returnLocation != null &&
        _numberOfDays > 0;
  }

  Future<void> _selectPickupDate(BuildContext context) async {
    final theme = Theme.of(context);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: theme.brightness == Brightness.dark
              ? ThemeData.dark().copyWith(
                  colorScheme: ColorScheme.dark(
                    primary: theme.colorScheme.primary,
                    onPrimary: theme.colorScheme.onPrimary,
                    surface: theme.colorScheme.surface,
                    onSurface: theme.colorScheme.onSurface,
                  ),
                  dialogBackgroundColor: theme.colorScheme.surface,
                )
              : ThemeData.light().copyWith(
                  colorScheme: ColorScheme.light(
                    primary: theme.colorScheme.primary,
                    onPrimary: theme.colorScheme.onPrimary,
                    surface: theme.colorScheme.surface,
                    onSurface: theme.colorScheme.onSurface,
                  ),
                  dialogBackgroundColor: theme.colorScheme.surface,
                ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _pickupDate = picked;
        // Reset return date if it's before pickup date
        if (_returnDate != null && _returnDate!.isBefore(picked)) {
          _returnDate = null;
        }
      });
    }
  }

  Future<void> _selectReturnDate(BuildContext context) async {
    final theme = Theme.of(context);
    final DateTime firstDate = _pickupDate?.add(const Duration(days: 1)) ??
        DateTime.now().add(const Duration(days: 1));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _returnDate ?? firstDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: theme.brightness == Brightness.dark
              ? ThemeData.dark().copyWith(
                  colorScheme: ColorScheme.dark(
                    primary: theme.colorScheme.primary,
                    onPrimary: theme.colorScheme.onPrimary,
                    surface: theme.colorScheme.surface,
                    onSurface: theme.colorScheme.onSurface,
                  ),
                  dialogBackgroundColor: theme.colorScheme.surface,
                )
              : ThemeData.light().copyWith(
                  colorScheme: ColorScheme.light(
                    primary: theme.colorScheme.primary,
                    onPrimary: theme.colorScheme.onPrimary,
                    surface: theme.colorScheme.surface,
                    onSurface: theme.colorScheme.onSurface,
                  ),
                  dialogBackgroundColor: theme.colorScheme.surface,
                ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _returnDate = picked;
      });
    }
  }

  Future<void> _showLocationPicker({required bool isPickup}) async {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isPickup
                    ? l10n.selectPickupLocation
                    : l10n.selectReturnLocation,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _locations.length,
                  itemBuilder: (context, index) {
                    final location = _locations[index];
                    final isSelected = isPickup
                        ? _pickupLocation == location
                        : _returnLocation == location;

                    return ListTile(
                      leading: Icon(
                        Icons.place,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                      ),
                      title: Text(
                        location,
                        style: TextStyle(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check, color: theme.colorScheme.primary)
                          : null,
                      onTap: () => Navigator.pop(modalContext, location),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        if (isPickup) {
          _pickupLocation = selected;
        } else {
          _returnLocation = selected;
        }
      });
    }
  }

  Future<void> _confirmRental() async {
    if (!_isFormValid) return;

    setState(() {
      _isProcessing = true;
    });

    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 800));

    final rental = Rental(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: SessionService.getCurrentUserId()!,
      carId: widget.carId,
      title: widget.carTitle ?? '',
      status: RentalStatus.active,
      imageAsset: widget.imageAsset ?? '',
      startDate: _pickupDate!,
      endDate: _returnDate!,
      pickupLocation: _pickupLocation!,
      dropoffLocation: _returnLocation!,
      price: _totalPrice,
      provider: widget.provider,
      rating: widget.rating,
    );

    if (mounted) {
      context.read<RentalCubit>().addRental(rental);

      setState(() {
        _isProcessing = false;
      });

      // Show success message
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.rentalConfirmedSuccessfully),
          backgroundColor: const Color(0xFF2ECC71),
          duration: const Duration(seconds: 2),
        ),
      );

      // Navigate back to home or rentals screen
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    final double buttonHeight = (56 * scale).clamp(44.0, 60.0);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: theme.colorScheme.onSurface, size: 20 * scale),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.rentalDetails,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 20 * scale,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Selection Section
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      label: l10n.pickupDate,
                      date: _pickupDate,
                      onTap: () => _selectPickupDate(context),
                      l10n: l10n,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDateField(
                      label: l10n.returnDate,
                      date: _returnDate,
                      onTap: () => _selectReturnDate(context),
                      l10n: l10n,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20 * scale),

              // Duration Display
              Text(
                l10n.durationDays(_numberOfDays),
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 12 * scale),

              // Info Banner
              Container(
                padding: EdgeInsets.all(12 * scale),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      size: 20 * scale,
                    ),
                    SizedBox(width: 12 * scale),
                    Expanded(
                      child: Text(
                        l10n.durationPriceUpdateInfo,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 13 * scale,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24 * scale),

              // Pickup Location
              _buildLocationField(
                label: l10n.pickupLocation,
                value: _pickupLocation,
                onTap: () => _showLocationPicker(isPickup: true),
                icon: Icons.location_on,
                l10n: l10n,
              ),
              SizedBox(height: 16 * scale),

              // Return Location
              _buildLocationField(
                label: l10n.returnLocation,
                value: _returnLocation,
                onTap: () => _showLocationPicker(isPickup: false),
                icon: Icons.arrow_downward,
                l10n: l10n,
              ),
              SizedBox(height: 32 * scale),

              // Price Summary Card
              Container(
                padding: EdgeInsets.all(20 * scale),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.priceSummary,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 18 * scale,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20 * scale),
                    _buildPriceRow(
                      l10n.baseRatePerDay,
                      _numberOfDays > 0 && widget.baseRatePerDay != null
                          ? '${NumberFormat('#,###').format(widget.baseRatePerDay!)} DA'
                          : '—',
                    ),
                    SizedBox(height: 12 * scale),
                    _buildPriceRow(
                      l10n.numberOfDays,
                      _numberOfDays > 0 ? _numberOfDays.toString() : '—',
                    ),
                    SizedBox(height: 12 * scale),
                    _buildPriceRow(
                      l10n.subtotal,
                      _numberOfDays > 0
                          ? '${NumberFormat('#,###').format(_subtotal)} DA'
                          : '—',
                    ),
                    SizedBox(height: 12 * scale),
                    _buildPriceRow(
                      l10n.taxesAndFees,
                      _numberOfDays > 0
                          ? '${NumberFormat('#,###').format(_taxesAndFees)} DA'
                          : '—',
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16 * scale),
                      child: Divider(
                          color:
                              theme.colorScheme.outline.withValues(alpha: 0.3),
                          height: 1),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.totalPrice,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              _numberOfDays > 0
                                  ? '${NumberFormat('#,###').format(_totalPrice)} DA'
                                  : l10n.willCalculateAutomatically,
                              style: TextStyle(
                                color: _numberOfDays > 0
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32 * scale),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                height: buttonHeight,
                child: ElevatedButton(
                  onPressed:
                      _isFormValid && !_isProcessing ? _confirmRental : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    disabledBackgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12 * scale),
                    ),
                    elevation: 0,
                    minimumSize: Size(double.infinity, buttonHeight),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l10n.confirm,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
              ),
              SizedBox(height: 20 * scale),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required AppLocalizations l10n,
  }) {
    final theme = Theme.of(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 14 * scale,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8 * scale),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: 12 * scale, vertical: 14 * scale),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.primary,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date != null
                      ? DateFormat('MM/dd/yyyy').format(date)
                      : l10n.datePlaceholder,
                  style: TextStyle(
                    color: date != null
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    fontSize: 14 * scale,
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  color: theme.colorScheme.primary,
                  size: 18 * scale,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationField({
    required String label,
    required String? value,
    required VoidCallback onTap,
    required IconData icon,
    required AppLocalizations l10n,
  }) {
    final theme = Theme.of(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 14 * scale,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8 * scale),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: 12 * scale, vertical: 14 * scale),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.primary,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value ?? l10n.selectLocation,
                    style: TextStyle(
                      color: value != null
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                      fontSize: 14 * scale,
                    ),
                  ),
                ),
                Icon(
                  icon == Icons.arrow_downward ? Icons.arrow_drop_down : icon,
                  color: theme.colorScheme.primary,
                  size: 20 * scale,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value) {
    final theme = Theme.of(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontSize: 15 * scale,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 15 * scale,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
