import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../data/repos/api/rentals_repository_api.dart';
import '../../../../data/services/session_service.dart';

class RentalDetailsScreen extends StatefulWidget {
  final Rental rental;
  final bool isViewOnly;

  const RentalDetailsScreen({
    super.key,
    required this.rental,
    this.isViewOnly = false,
  });

  @override
  State<RentalDetailsScreen> createState() => _RentalDetailsScreenState();
}

class _RentalDetailsScreenState extends State<RentalDetailsScreen> {
  late TextEditingController _pickupLocationController;
  late TextEditingController _dropoffLocationController;
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.rental.startDate;
    _endDate = widget.rental.endDate;
    _pickupLocationController =
        TextEditingController(text: widget.rental.pickupLocation);
    _dropoffLocationController =
        TextEditingController(text: widget.rental.dropoffLocation);
  }

  @override
  void dispose() {
    _pickupLocationController.dispose();
    _dropoffLocationController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    if (_isEditing) {
      // Reset changes
      _startDate = widget.rental.startDate;
      _endDate = widget.rental.endDate;
      _pickupLocationController.text = widget.rental.pickupLocation;
      _dropoffLocationController.text = widget.rental.dropoffLocation;
    }
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveChanges() {
    if (_pickupLocationController.text.trim().isEmpty ||
        _dropoffLocationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pickup and dropoff locations are required'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );

    // Call API to update rental
    final sessionService = SessionService();
    final rentalsRepository = RentalsRepositoryApi(
      baseUrl: 'http://localhost:3000',
      sessionService: sessionService,
    );

    rentalsRepository
        .updateRental(
          rentalId: widget.rental.id,
          startDate: _startDate,
          endDate: _endDate,
          pickupLocation: _pickupLocationController.text.trim(),
          dropoffLocation: _dropoffLocationController.text.trim(),
        )
        .then((success) {
      Navigator.of(context).pop(); // Close loading dialog

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context)!.rentalUpdatedSuccessfully),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        setState(() {
          _isEditing = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update rental'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Ensure end date is after start date
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final numberOfDays = _endDate.difference(_startDate).inDays;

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
          l10n?.rentalDetails ?? 'Rental Details',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!widget.isViewOnly && widget.rental.status == RentalStatus.pendingApproval)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Center(
                child: TextButton(
                  onPressed: _toggleEditMode,
                  child: Text(
                    _isEditing ? l10n?.cancel ?? 'Cancel' : l10n?.edit ?? 'Edit',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.rental.imageAsset,
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 250,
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
            const SizedBox(height: 24),

            // Car Title and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.rental.title,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.rental.provider,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.rental.statusColor?.withOpacity(0.2) ??
                        Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.rental.statusColor?.withOpacity(0.5) ??
                          Colors.grey.withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    widget.rental.statusText,
                    style: TextStyle(
                      color: widget.rental.statusColor ?? Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Rental Dates Section
            _DetailSection(
              title: l10n?.rentalPeriod ?? 'Rental Period',
              isEditing: _isEditing,
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: l10n?.startDate ?? 'Start Date',
                    value: DateFormat('MMM d, yyyy').format(_startDate),
                    onTap: _isEditing
                        ? () => _selectDate(context, true)
                        : null,
                    theme: theme,
                  ),
                  const SizedBox(height: 16),
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: l10n?.endDate ?? 'End Date',
                    value: DateFormat('MMM d, yyyy').format(_endDate),
                    onTap: _isEditing
                        ? () => _selectDate(context, false)
                        : null,
                    theme: theme,
                  ),
                  const SizedBox(height: 12),
                  Divider(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.1)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.numberOfDays ?? 'Number of Days',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '$numberOfDays ${l10n?.days ?? 'days'}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Locations Section
            _DetailSection(
              title: l10n?.locations ?? 'Locations',
              isEditing: _isEditing,
              child: Column(
                children: [
                  if (_isEditing)
                    Column(
                      children: [
                        _EditableLocationField(
                          label: l10n?.pickupLocation ?? 'Pickup Location',
                          controller: _pickupLocationController,
                          icon: Icons.location_on,
                          theme: theme,
                        ),
                        const SizedBox(height: 16),
                        _EditableLocationField(
                          label: l10n?.dropoffLocation ?? 'Dropoff Location',
                          controller: _dropoffLocationController,
                          icon: Icons.location_on,
                          theme: theme,
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _DetailRow(
                          icon: Icons.location_on,
                          label: l10n?.pickupLocation ?? 'Pickup Location',
                          value: widget.rental.pickupLocation,
                          theme: theme,
                        ),
                        const SizedBox(height: 16),
                        _DetailRow(
                          icon: Icons.location_on,
                          label: l10n?.dropoffLocation ?? 'Dropoff Location',
                          value: widget.rental.dropoffLocation,
                          theme: theme,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Pricing Section
            _DetailSection(
              title: l10n?.pricing ?? 'Pricing',
              isEditing: _isEditing,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${l10n?.pricePerDay ?? 'Price per day'}:',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${NumberFormat('#,###').format(widget.rental.price)} ${l10n?.dzd ?? 'DZD'}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.1)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.total ?? 'Total',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${NumberFormat('#,###').format(widget.rental.price * numberOfDays)} ${l10n?.dzd ?? 'DZD'}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Save button (visible when editing)
            if (_isEditing)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                  ),
                  child: Text(
                    l10n?.save ?? 'Save Changes',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isEditing;

  const _DetailSection({
    required this.title,
    required this.child,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEditing
              ? theme.colorScheme.primary.withValues(alpha: 0.3)
              : theme.colorScheme.onSurface.withValues(alpha: 0.1),
          width: isEditing ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final ThemeData theme;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.edit,
              color: theme.colorScheme.primary,
              size: 18,
            ),
        ],
      ),
    );
  }
}

class _EditableLocationField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final ThemeData theme;

  const _EditableLocationField({
    required this.label,
    required this.controller,
    required this.icon,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: theme.colorScheme.primary,
        ),
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
      style: TextStyle(
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
