import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';

class CheckoutScreen extends StatefulWidget {
  final String? carTitle;
  final String? imageAsset;
  final double? baseRatePerDay;
  final String heroTag;
  final String provider;
  final double rating;

  const CheckoutScreen({
    super.key,
    this.carTitle,
    this.imageAsset,
    this.baseRatePerDay,
    this.heroTag = 'car',
    this.provider = 'Provider',
    this.rating = 0.0,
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
  ];

  void _showLocationPicker(BuildContext context, bool isPickup) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isPickup ? l10n.selectPickupLocation : l10n.selectReturnLocation,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: _locations.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        _locations[index],
                        style: const TextStyle(color: Colors.white70),
                      ),
                      onTap: () {
                        setState(() {
                          if (isPickup) {
                            _pickupLocation = _locations[index];
                          } else {
                            _returnLocation = _locations[index];
                          }
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, bool isPickup) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = isPickup
        ? (_pickupDate ?? now)
        : (_returnDate ?? _pickupDate?.add(const Duration(days: 1)) ?? now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: isPickup ? now : (_pickupDate ?? now),
      lastDate: DateTime(now.year + 1),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF7A3BE6),
              onPrimary: Colors.white,
              surface: Color(0xFF2A2A2A),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isPickup) {
          _pickupDate = picked;
          if (_returnDate != null && _returnDate!.isBefore(picked)) {
            _returnDate = null;
          }
        } else {
          _returnDate = picked;
        }
      });
    }
  }

  int get _rentalDays {
    if (_pickupDate == null || _returnDate == null) return 0;
    return _returnDate!.difference(_pickupDate!).inDays + 1;
  }

  double get _totalPrice {
    if (widget.baseRatePerDay == null) return 0.0;
    return widget.baseRatePerDay! * _rentalDays;
  }

  void _processBooking() {
    if (_pickupDate != null && _returnDate != null) {
      setState(() => _isProcessing = true);

      final newRental = Rental(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: widget.carTitle ?? 'Unknown Car',
        provider: widget.provider,
        imageAsset: widget.imageAsset ?? 'assets/images/default_car.png',
        startDate: _pickupDate!,
        endDate: _returnDate!,
        pickupLocation: _pickupLocation ?? 'Unknown Location',
        dropoffLocation: _returnLocation ?? 'Unknown Location',
        price: _totalPrice,
        status: RentalStatus.active,
        rating: widget.rating,
      );

      context.read<RentalCubit>().addRental(newRental);

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/my-rentals',
            (route) => route.isFirst,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20 * scale),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Hero(
                tag: widget.heroTag,
                child: Image.asset(
                  widget.imageAsset ?? 'assets/images/default_car.png',
                  height: 180 * scale,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 20 * scale),
            Text(
              widget.carTitle ?? 'Car Model',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 30 * scale),
            _buildDropdown(
              l10n.pickupLocation,
              _pickupLocation,
              Icons.location_on,
              scale,
              () => _showLocationPicker(context, true),
              l10n,
            ),
            SizedBox(height: 16 * scale),
            _buildDropdown(
              l10n.selectReturnLocation,
              _returnLocation,
              Icons.assignment_return,
              scale,
              () => _showLocationPicker(context, false),
              l10n,
            ),
            SizedBox(height: 16 * scale),
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    label: l10n.pickupLabel,
                    date: _pickupDate,
                    onTap: () => _selectDate(context, true),
                    scale: scale,
                    l10n: l10n,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDateField(
                    label: l10n.returnDate,
                    date: _returnDate,
                    onTap: () => _selectDate(context, false),
                    scale: scale,
                    l10n: l10n,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20 * scale),
            Text(
              l10n.durationDays(_rentalDays),
              style: TextStyle(
                color: const Color(0xFF7A3BE6),
                fontSize: 16 * scale,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(color: Colors.white24, height: 40),
            _buildPriceRow(
              l10n.totalLabel,
              '\$${_totalPrice.toStringAsFixed(2)}',
              scale,
            ),
            SizedBox(height: 30 * scale),
            SizedBox(
              width: double.infinity,
              height: 56 * scale,
              child: ElevatedButton(
                onPressed: _isProcessing
                    ? null
                    : (_pickupDate != null && _returnDate != null
                        ? _processBooking
                        : null),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A3BE6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                ),
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        l10n.confirm,
                        style: TextStyle(
                          fontSize: 18 * scale,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            if (_pickupDate == null || _returnDate == null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: Text(
                    l10n.willCalculateAutomatically,
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 12 * scale,
                    ),
                  ),
                ),
              ),
            SizedBox(height: 20 * scale),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required double scale,
    required AppLocalizations l10n,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12 * scale),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12 * scale,
              ),
            ),
            SizedBox(height: 4 * scale),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: const Color(0xFF7A3BE6),
                  size: 16 * scale,
                ),
                SizedBox(width: 8 * scale),
                Text(
                  date != null
                      ? DateFormat('MMM dd, yyyy').format(date)
                      : l10n.datePlaceholder,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String? value,
    IconData icon,
    double scale,
    VoidCallback onTap,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14 * scale,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8 * scale),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: 16 * scale, vertical: 14 * scale),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: value != null ? const Color(0xFF7A3BE6) : Colors.white10,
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
                      color: value != null ? Colors.white : Colors.white38,
                      fontSize: 14 * scale,
                    ),
                  ),
                ),
                Icon(
                  icon == Icons.arrow_downward ? Icons.arrow_drop_down : icon,
                  color: const Color(0xFF7A3BE6),
                  size: 20 * scale,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, double scale) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 15 * scale,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 15 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}