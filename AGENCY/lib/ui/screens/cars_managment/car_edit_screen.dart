import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../BLOC/cars/cars_cubit.dart';
import '../../../BLOC/cars/cars_state.dart';
import 'dart:io';
import '../../../shared_widgets/multi_image_picker_widget.dart';

class CarEditScreen extends StatefulWidget {
  final Map<String, dynamic> car;

  const CarEditScreen({super.key, required this.car});

  @override
  State<CarEditScreen> createState() => _CarEditScreenState();
}

class _CarEditScreenState extends State<CarEditScreen> {
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _colorController;
  late TextEditingController _licensePlateController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _seatsController;
  late TextEditingController _doorsController;

  final TextEditingController _pickupLocationController =
      TextEditingController();
  final TextEditingController _returnLocationController =
      TextEditingController();

  List<dynamic> _selectedImages = []; // Mixed List<File> and List<String>

  // Location lists
  late List<String> _pickupLocations;
  late List<String> _returnLocations;

  late String _selectedCategory;
  late String _selectedBodyType;
  late String _selectedStatus;
  late String _selectedTransmission;
  late String _selectedFuelType;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final pricing = widget.car['pricing'] as Map<String, dynamic>? ?? {};

    _brandController = TextEditingController(text: widget.car['brand'] ?? '');
    _modelController = TextEditingController(text: widget.car['model'] ?? '');
    _yearController = TextEditingController(
      text: '${widget.car['year'] ?? ''}',
    );
    _colorController = TextEditingController(text: widget.car['color'] ?? '');
    _licensePlateController = TextEditingController(
      text: widget.car['license_plate'] ?? '',
    );
    _priceController = TextEditingController(text: '${pricing['1'] ?? '0'}');
    _descriptionController = TextEditingController(
      text: widget.car['description'] ?? '',
    );
    _seatsController = TextEditingController(
      text: '${widget.car['seats'] ?? ''}',
    );
    _doorsController = TextEditingController(
      text: '${widget.car['doors'] ?? ''}',
    );

    // Initialize images
    final images = widget.car['images'];
    if (images != null && images is List && images.isNotEmpty) {
      // Sort by position if available, otherwise native order
      // Assuming images is List of objects {image_url, position, ...}
      final sortedImages = List.from(images);

      // Use helper to safe parse position
      int getPosition(dynamic img) {
        if (img is Map && img.containsKey('position')) {
          return img['position'] is int
              ? img['position']
              : int.tryParse('${img['position']}') ?? 999;
        }
        return 999;
      }

      sortedImages.sort((a, b) => getPosition(a).compareTo(getPosition(b)));

      _selectedImages = sortedImages
          .map((img) {
            if (img is Map) return img['image_url'] ?? '';
            return img.toString();
          })
          .where((url) => url.isNotEmpty)
          .toList();
    }

    _selectedCategory = (widget.car['category'] ?? 'daily commute')
        .toString()
        .toLowerCase();
    _selectedBodyType = (widget.car['body_type'] ?? 'sedan')
        .toString()
        .toLowerCase();
    _selectedStatus = (widget.car['availability_status'] ?? 'available')
        .toString()
        .toLowerCase();
    _selectedTransmission = (widget.car['transmission'] ?? 'automatic')
        .toString()
        .toLowerCase();
    _selectedFuelType = (widget.car['fuel_type'] ?? 'gasoline')
        .toString()
        .toLowerCase();

    // Initialize location lists
    final pickupLocs = widget.car['available_pickup_locations'];
    _pickupLocations = pickupLocs is List ? List<String>.from(pickupLocs) : [];
    final returnLocs = widget.car['available_return_locations'];
    _returnLocations = returnLocs is List ? List<String>.from(returnLocs) : [];
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _colorController.dispose();
    _licensePlateController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _seatsController.dispose();
    _doorsController.dispose();
    _pickupLocationController.dispose();
    _returnLocationController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      // Build updated car data matching backend schema
      // Build updated car data matching backend schema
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
        'pricing': {'1': _priceController.text},
        'availabilityStatus': _selectedStatus,
        'description': _descriptionController.text.trim(),
        'availablePickupLocations': _pickupLocations,
        'availableReturnLocations': _returnLocations,
      };

      // Call CarsCubit to update the car with mixed images
      context.read<CarsCubit>().updateCar(
        widget.car['id'],
        carData,
        _selectedImages,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CarsCubit, CarsState>(
      listener: (context, state) {
        if (state is CarUpdated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.carUpdatedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state is CarsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 2,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.editCar,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.check, color: AppColors.primary),
              label: Text(
                AppLocalizations.of(context)!.save,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Basic Information Section
                _buildSectionTitle(
                  AppLocalizations.of(context)!.basicInformation,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _brandController,
                  label: AppLocalizations.of(context)!.brand,
                  icon: Icons.directions_car,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.brandRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _modelController,
                  label: AppLocalizations.of(context)!.model,
                  icon: Icons.car_rental,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.modelRequired;
                    }
                    return null;
                  },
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
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.required;
                          }
                          final year = int.tryParse(value);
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
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.required;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _licensePlateController,
                  label: AppLocalizations.of(context)!.license,
                  icon: Icons.badge,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.licensePlateRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.type,
                  value: _selectedCategory,
                  items: [
                    'daily commute',
                    'family',
                    'business',
                    'adventure / off-road',
                    'vacation',
                    'luxury / vip',
                    'event',
                    'airport transfer',
                  ],
                  onChanged: (value) {
                    setState(() => _selectedCategory = value!);
                  },
                  localizedItemBuilder: (item) =>
                      _getLocalizedCategory(context, item),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.bodyType,
                  value: _selectedBodyType,
                  items: [
                    'sedan',
                    'suv',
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
                  ],
                  onChanged: (value) {
                    setState(() => _selectedBodyType = value!);
                  },
                  localizedItemBuilder: (item) =>
                      _getLocalizedBodyType(context, item),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.status,
                  value: _selectedStatus,
                  items: ['available', 'rented', 'maintenance', 'reserved'],
                  onChanged: (value) {
                    setState(() => _selectedStatus = value!);
                  },
                  localizedItemBuilder: (item) =>
                      _getLocalizedStatus(context, item),
                ),
                const SizedBox(height: 24),

                // Pricing Section
                _buildSectionTitle(AppLocalizations.of(context)!.pricingDzd),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _priceController,
                  label: AppLocalizations.of(context)!.pricePerDay,
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.required;
                    }
                    if (int.tryParse(value) == null) {
                      return AppLocalizations.of(context)!.invalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Description Section
                _buildSectionTitle(
                  AppLocalizations.of(context)!.descriptionOptional,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _descriptionController,
                  label: AppLocalizations.of(context)!.descriptionOptional,
                  icon: Icons.description,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),

                // Pickup Locations
                _buildSectionTitle(
                  AppLocalizations.of(context)!.pickupLocation,
                ),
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
                _buildSectionTitle(
                  AppLocalizations.of(context)!.returnLocation,
                ),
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

                // Image Section
                _buildSectionTitle(AppLocalizations.of(context)!.images),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.uploadImagesHint,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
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

                // Specifications Section
                _buildSectionTitle(
                  AppLocalizations.of(context)!.specifications,
                ),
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
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.required;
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
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.required;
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
                  items: ['automatic', 'manual'],
                  onChanged: (value) {
                    setState(() => _selectedTransmission = value!);
                  },
                  localizedItemBuilder: (item) =>
                      _getLocalizedTransmission(context, item),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: AppLocalizations.of(context)!.fuelType,
                  value: _selectedFuelType,
                  items: ['gasoline', 'diesel', 'lpg', 'electric', 'hybrid'],
                  onChanged: (value) {
                    setState(() => _selectedFuelType = value!);
                  },
                  localizedItemBuilder: (item) =>
                      _getLocalizedFuelType(context, item),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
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
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      dropdownColor: Theme.of(context).colorScheme.surface,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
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
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g., Main Office, Airport',
                  hintStyle: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withOpacity(0.5),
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
                labelStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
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

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required void Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 24, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  String _getLocalizedCategory(BuildContext context, String category) {
    final l10n = AppLocalizations.of(context)!;
    switch (category.toLowerCase()) {
      case 'daily commute':
        return l10n.dailyCommute;
      case 'family':
        return l10n.family;
      case 'business':
        return l10n.business;
      case 'adventure / off-road':
        return l10n.adventureOffRoad;
      case 'vacation':
        return l10n.vacation;
      case 'luxury / vip':
        return l10n.luxuryVip;
      case 'event':
        return l10n.event;
      case 'airport transfer':
        return l10n.airportTransfer;
      default:
        return category;
    }
  }

  String _getLocalizedBodyType(BuildContext context, String bodyType) {
    final l10n = AppLocalizations.of(context)!;
    switch (bodyType.toLowerCase()) {
      case 'sedan':
        return l10n.sedan;
      case 'suv':
        return l10n.suv;
      case 'hatchback':
        return l10n.hatchback;
      case 'coupe':
        return l10n.coupe;
      case 'convertible':
        return l10n.convertible;
      case 'truck':
        return l10n.truck;
      case 'van':
        return l10n.van;
      case 'minivan':
        return l10n.minivan;
      case 'crossover':
        return l10n.crossover;
      case 'pickup':
        return l10n.pickup;
      case 'wagon':
        return l10n.wagon;
      case 'jeep':
        return l10n.jeep;
      case 'sport':
        return l10n.sport;
      case 'microcar':
        return l10n.microcar;
      case 'electric':
        return l10n.electric;
      case 'other':
        return l10n.other;
      default:
        return bodyType;
    }
  }

  String _getLocalizedTransmission(BuildContext context, String transmission) {
    final l10n = AppLocalizations.of(context)!;
    switch (transmission.toLowerCase()) {
      case 'automatic':
        return l10n.automatic;
      case 'manual':
        return l10n.manual;
      default:
        return transmission;
    }
  }

  String _getLocalizedFuelType(BuildContext context, String fuelType) {
    final l10n = AppLocalizations.of(context)!;
    switch (fuelType.toLowerCase()) {
      case 'gasoline':
        return l10n.gasoline;
      case 'diesel':
        return l10n.diesel;
      case 'electric':
        return l10n.electric;
      case 'hybrid':
        return l10n.hybrid;
      default:
        return fuelType;
    }
  }

  String _getLocalizedStatus(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status.toLowerCase()) {
      case 'available':
        return l10n.available;
      case 'rented':
        return l10n.rented;
      case 'reserved':
        return l10n.reserved;
      case 'maintenance':
        return l10n.maintenance;
      default:
        return status;
    }
  }
}
