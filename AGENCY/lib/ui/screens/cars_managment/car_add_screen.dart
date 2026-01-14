import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import '../../../core/constants.dart';
import '../../../BLOC/cars/cars_cubit.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../BLOC/cars/cars_state.dart';
import '../../../shared_widgets/multi_image_picker_widget.dart';

class CarAddScreen extends StatefulWidget {
  const CarAddScreen({super.key});

  @override
  State<CarAddScreen> createState() => _CarAddScreenState();
}

class _CarAddScreenState extends State<CarAddScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  List<dynamic> _selectedImages = [];

  // Controllers
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _licensePlateController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController();
  final TextEditingController _doorsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _price1DayController = TextEditingController();
  final TextEditingController _price3DaysController = TextEditingController();
  final TextEditingController _price7DaysController = TextEditingController();
  final TextEditingController _pickupLocationController =
      TextEditingController();
  final TextEditingController _returnLocationController =
      TextEditingController();

  // Location lists
  List<String> _pickupLocations = [];
  List<String> _returnLocations = [];

  // Dropdown values
  String _selectedCategory = 'daily commute';
  String _selectedBodyType = 'sedan';
  String _selectedTransmission = 'automatic';
  String _selectedFuelType = 'gasoline';
  String _selectedStatus = 'available';

  final List<String> _categories = [
    'daily commute',
    'family',
    'business',
    'adventure / off-road',
    'vacation',
    'luxury / vip',
    'event',
    'airport transfer',
  ];

  final List<String> _bodyTypes = [
    'sedan',
    'SUV',
    'hatchback',
    'coupe',
    'convertible',
    'truck',
    'van',
    'minivan',
    'crossover',
    'pickup',
    'wagon',
    'jeep',
    'sport',
    'microcar',
    'electric',
    'other',
  ];

  final List<String> _transmissions = ['automatic', 'manual'];
  final List<String> _fuelTypes = ['gasoline', 'diesel', 'electric', 'hybrid'];
  final List<String> _statuses = [
    'available',
    'rented',
    'reserved',
    'maintenance',
  ];

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _colorController.dispose();
    _licensePlateController.dispose();
    _seatsController.dispose();
    _doorsController.dispose();
    _descriptionController.dispose();
    _price1DayController.dispose();
    _price3DaysController.dispose();
    _price7DaysController.dispose();
    _pickupLocationController.dispose();
    _returnLocationController.dispose();
    super.dispose();
  }

  Future<void> _addCar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    // Build pricing object
    final pricing = {
      '1': _price1DayController.text,
      '3': _price3DaysController.text.isEmpty
          ? _price1DayController.text
          : _price3DaysController.text,
      '7': _price7DaysController.text.isEmpty
          ? _price1DayController.text
          : _price7DaysController.text,
    };

    // Build car data matching backend schema
    final carData = {
      'category': _selectedCategory,
      'bodyType': _selectedBodyType,
      'brand': _brandController.text.trim(),
      'model': _modelController.text.trim(),
      'year': int.parse(_yearController.text),
      'transmission': _selectedTransmission,
      'fuelType': _selectedFuelType,
      'seats': int.parse(_seatsController.text),
      'doors': int.parse(_doorsController.text),
      'color': _colorController.text.trim(),
      'licensePlate': _licensePlateController.text.trim(),
      'pricing': pricing,
      'availabilityStatus': _selectedStatus,
      'description': _descriptionController.text.trim(),
      'availablePickupLocations': _pickupLocations,
      'availableReturnLocations': _returnLocations,
      // 'imageUrl' is handled separately via multi-image upload
    };

    try {
      // Create car via Cubit with images
      await context.read<CarsCubit>().createCar(carData, _selectedImages);

      // Image upload is handled within the Cubit's createCar method

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.carAddedSuccess),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.error}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.addNewCar,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: _addCar,
              icon: const Icon(Icons.check, color: AppColors.primary),
              label: Text(
                AppLocalizations.of(context)!.add,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: BlocListener<CarsCubit, CarsState>(
        listener: (context, state) {
          if (state is CarCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.carAddedSuccess),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is CarsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Basic Information
                _buildSectionTitle(AppLocalizations.of(context)!.basicInformation),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _brandController,
                  label: AppLocalizations.of(context)!.brand,
                  icon: Icons.directions_car,
                  hint: 'e.g., Toyota, BMW',
                  validator: (value) =>
                      value?.isEmpty ?? true ? AppLocalizations.of(context)!.brandRequired : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _modelController,
                  label: AppLocalizations.of(context)!.model,
                  icon: Icons.car_rental,
                  hint: 'e.g., Camry, X5',
                  validator: (value) =>
                      value?.isEmpty ?? true ? AppLocalizations.of(context)!.modelRequired : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _yearController,
                        label: AppLocalizations.of(context)!.year,
                        icon: Icons.calendar_today,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return AppLocalizations.of(context)!.required;
                          final year = int.tryParse(value!);
                          if (year == null || year < 1990 || year > 2030) {
                            return AppLocalizations.of(context)!.invalidYear;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _colorController,
                        label: AppLocalizations.of(context)!.color,
                        icon: Icons.palette,
                        hint: 'e.g., Black',
                        validator: (value) =>
                            value?.isEmpty ?? true ? AppLocalizations.of(context)!.required : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _licensePlateController,
                  label: AppLocalizations.of(context)!.license,
                  icon: Icons.badge,
                  hint: 'e.g., ABC-1234',
                  validator: (value) => value?.isEmpty ?? true
                      ? AppLocalizations.of(context)!.licensePlateRequired
                      : null,
                ),
                const SizedBox(height: 24),

                // Category & Type
                _buildSectionTitle(AppLocalizations.of(context)!.categoryType),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.type,
                  value: _selectedCategory,
                  items: _categories,
                  onChanged: (value) =>
                      setState(() => _selectedCategory = value!),
                  localizedItemBuilder: (item) => _getLocalizedCategory(context, item),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.bodyType,
                  value: _selectedBodyType,
                  items: _bodyTypes,
                  onChanged: (value) =>
                      setState(() => _selectedBodyType = value!),
                  localizedItemBuilder: (item) => _getLocalizedBodyType(context, item),
                ),
                const SizedBox(height: 24),

                // Specifications
                _buildSectionTitle(AppLocalizations.of(context)!.specifications),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _seatsController,
                        label: AppLocalizations.of(context)!.seats,
                        icon: Icons.event_seat,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return AppLocalizations.of(context)!.required;
                          final seats = int.tryParse(value!);
                          if (seats == null || seats < 2 || seats > 20) {
                            return AppLocalizations.of(context)!.invalid;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _doorsController,
                        label: AppLocalizations.of(context)!.doors,
                        icon: Icons.door_front_door,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return AppLocalizations.of(context)!.required;
                          final doors = int.tryParse(value!);
                          if (doors == null || doors < 2 || doors > 6) {
                            return AppLocalizations.of(context)!.invalid;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.transmission,
                  value: _selectedTransmission,
                  items: _transmissions,
                  onChanged: (value) =>
                      setState(() => _selectedTransmission = value!),
                  localizedItemBuilder: (item) => _getLocalizedTransmission(context, item),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.fuelType,
                  value: _selectedFuelType,
                  items: _fuelTypes,
                  onChanged: (value) =>
                      setState(() => _selectedFuelType = value!),
                  localizedItemBuilder: (item) => _getLocalizedFuelType(context, item),
                ),
                const SizedBox(height: 24),

                // Pricing
                _buildSectionTitle(AppLocalizations.of(context)!.pricingDzd),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _price1DayController,
                  label: AppLocalizations.of(context)!.oneDayPrice,
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  hint: 'e.g., 5000',
                  validator: (value) {
                    if (value?.isEmpty ?? true) return AppLocalizations.of(context)!.required;
                    if (int.tryParse(value!) == null) return AppLocalizations.of(context)!.invalid;
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _price3DaysController,
                  label: AppLocalizations.of(context)!.threeDaysPrice,
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  hint: AppLocalizations.of(context)!.leaveEmptyForBase,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _price7DaysController,
                  label: AppLocalizations.of(context)!.sevenDaysPrice,
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  hint: AppLocalizations.of(context)!.leaveEmptyForBase,
                ),
                const SizedBox(height: 24),

                // Status
                _buildSectionTitle(AppLocalizations.of(context)!.availability),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.status,
                  value: _selectedStatus,
                  items: _statuses,
                  onChanged: (value) =>
                      setState(() => _selectedStatus = value!),
                  localizedItemBuilder: (item) => _getLocalizedStatus(context, item),
                ),
                const SizedBox(height: 24),

                // Description
                _buildSectionTitle(AppLocalizations.of(context)!.descriptionOptional),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _descriptionController,
                  label: AppLocalizations.of(context)!.descriptionOptional,
                  icon: Icons.description,
                  maxLines: 4,
                  hint: AppLocalizations.of(context)!.addDescriptionHint,
                ),
                const SizedBox(height: 24),

                // Pickup Locations
                _buildSectionTitle(AppLocalizations.of(context)!.pickupLocation),
                const SizedBox(height: 16),
                _buildLocationInput(
                  controller: _pickupLocationController,
                  locations: _pickupLocations,
                  onAdd: () {
                    if (_pickupLocationController.text.trim().isNotEmpty) {
                      setState(() {
                        _pickupLocations.add(
                          _pickupLocationController.text.trim(),
                        );
                        _pickupLocationController.clear();
                      });
                    }
                  },
                  onRemove: (index) {
                    setState(() => _pickupLocations.removeAt(index));
                  },
                ),
                const SizedBox(height: 24),

                // Return Locations
                _buildSectionTitle(AppLocalizations.of(context)!.returnLocation),
                const SizedBox(height: 16),
                _buildLocationInput(
                  controller: _returnLocationController,
                  locations: _returnLocations,
                  onAdd: () {
                    if (_returnLocationController.text.trim().isNotEmpty) {
                      setState(() {
                        _returnLocations.add(
                          _returnLocationController.text.trim(),
                        );
                        _returnLocationController.clear();
                      });
                    }
                  },
                  onRemove: (index) {
                    setState(() => _returnLocations.removeAt(index));
                  },
                ),
                const SizedBox(height: 24),

                // Image Upload
                _buildSectionTitle(AppLocalizations.of(context)!.images),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.uploadImagesHint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                MultiImagePickerWidget(
                  selectedImages: _selectedImages,
                  onImagesChanged: (images) {
                    setState(() {
                      _selectedImages = images;
                    });
                  },
                ),
                const SizedBox(height: 24),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        hintStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
          fontSize: 14,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
    String Function(String)? localizedItemBuilder,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      dropdownColor: Theme.of(context).colorScheme.surface,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 14,
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(localizedItemBuilder?.call(item) ?? item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildLocationInput({
    required TextEditingController controller,
    required List<String> locations,
    required VoidCallback onAdd,
    required Function(int) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'e.g., Main Office, Airport',
                  hintStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onAdd,
              icon: const Icon(
                Icons.add_circle,
                color: AppColors.primary,
                size: 32,
              ),
            ),
          ],
        ),
        if (locations.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: locations.asMap().entries.map((entry) {
              return Chip(
                label: Text(entry.value),
                labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                deleteIcon: Icon(
                  Icons.close,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onDeleted: () => onRemove(entry.key),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  String _getLocalizedCategory(BuildContext context, String category) {
    final l10n = AppLocalizations.of(context)!;
    switch (category.toLowerCase()) {
      case 'daily commute': return l10n.dailyCommute;
      case 'family': return l10n.family;
      case 'business': return l10n.business;
      case 'adventure / off-road': return l10n.adventureOffRoad;
      case 'vacation': return l10n.vacation;
      case 'luxury / vip': return l10n.luxuryVip;
      case 'event': return l10n.event;
      case 'airport transfer': return l10n.airportTransfer;
      default: return category;
    }
  }

  String _getLocalizedBodyType(BuildContext context, String bodyType) {
    final l10n = AppLocalizations.of(context)!;
    switch (bodyType.toLowerCase()) {
      case 'sedan': return l10n.sedan;
      case 'suv': return l10n.suv;
      case 'hatchback': return l10n.hatchback;
      case 'coupe': return l10n.coupe;
      case 'convertible': return l10n.convertible;
      case 'truck': return l10n.truck;
      case 'van': return l10n.van;
      case 'minivan': return l10n.minivan;
      case 'crossover': return l10n.crossover;
      case 'pickup': return l10n.pickup;
      case 'wagon': return l10n.wagon;
      case 'jeep': return l10n.jeep;
      case 'sport': return l10n.sport;
      case 'microcar': return l10n.microcar;
      case 'electric': return l10n.electric;
      case 'other': return l10n.other;
      default: return bodyType;
    }
  }

  String _getLocalizedTransmission(BuildContext context, String transmission) {
    final l10n = AppLocalizations.of(context)!;
    switch (transmission.toLowerCase()) {
      case 'automatic': return l10n.automatic;
      case 'manual': return l10n.manual;
      default: return transmission;
    }
  }

  String _getLocalizedFuelType(BuildContext context, String fuelType) {
    final l10n = AppLocalizations.of(context)!;
    switch (fuelType.toLowerCase()) {
      case 'gasoline': return l10n.gasoline;
      case 'diesel': return l10n.diesel;
      case 'electric': return l10n.electric;
      case 'hybrid': return l10n.hybrid;
      default: return fuelType;
    }
  }

  String _getLocalizedStatus(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status.toLowerCase()) {
      case 'available': return l10n.available;
      case 'rented': return l10n.rented;
      case 'reserved': return l10n.reserved;
      case 'maintenance': return l10n.maintenance;
      default: return status;
    }
  }
}
