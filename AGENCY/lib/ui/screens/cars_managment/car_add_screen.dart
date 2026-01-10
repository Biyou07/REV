import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants.dart';
import '../../../BLOC/cars/cars_cubit.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../BLOC/cars/cars_state.dart';

class CarAddScreen extends StatefulWidget {
  const CarAddScreen({super.key});

  @override
  State<CarAddScreen> createState() => _CarAddScreenState();
}

class _CarAddScreenState extends State<CarAddScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controllers
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _licensePlateController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController();
  final TextEditingController _doorsController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _price1DayController = TextEditingController();
  final TextEditingController _price3DaysController = TextEditingController();
  final TextEditingController _price7DaysController = TextEditingController();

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
    _imageUrlController.dispose();
    _price1DayController.dispose();
    _price3DaysController.dispose();
    _price7DaysController.dispose();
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
      'availablePickupLocations': [], // Empty for now
      'availableReturnLocations': [], // Empty for now
      'imageUrl': _imageUrlController.text.trim(), // Include image URL
    };

    try {
      // Create car via Cubit
      await context.read<CarsCubit>().createCar(carData);

      // After car is created, we need to add the image if provided
      if (_imageUrlController.text.trim().isNotEmpty) {
        // For now, we'll just include it in a success message
        // In a real app, you'd upload to car_images table
        print('Image URL to add: ${_imageUrlController.text.trim()}');
      }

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add New Car',
          style: TextStyle(
            color: AppColors.textPrimary,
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
              label: const Text(
                'Add',
                style: TextStyle(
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
              const SnackBar(
                content: Text('Car added successfully!'),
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
                _buildSectionTitle('Basic Information'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _brandController,
                  label: 'Brand',
                  icon: Icons.directions_car,
                  hint: 'e.g., Toyota, BMW',
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Brand is required' : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _modelController,
                  label: 'Model',
                  icon: Icons.car_rental,
                  hint: 'e.g., Camry, X5',
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Model is required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _yearController,
                        label: 'Year',
                        icon: Icons.calendar_today,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Required';
                          final year = int.tryParse(value!);
                          if (year == null || year < 1990 || year > 2030) {
                            return 'Invalid year';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _colorController,
                        label: 'Color',
                        icon: Icons.palette,
                        hint: 'e.g., Black',
                        validator: (value) =>
                            value?.isEmpty ?? true ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _licensePlateController,
                  label: 'License Plate',
                  icon: Icons.badge,
                  hint: 'e.g., ABC-1234',
                  validator: (value) => value?.isEmpty ?? true
                      ? 'License plate is required'
                      : null,
                ),
                const SizedBox(height: 24),

                // Category & Type
                _buildSectionTitle('Category & Type'),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Category',
                  value: _selectedCategory,
                  items: _categories,
                  onChanged: (value) =>
                      setState(() => _selectedCategory = value!),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Body Type',
                  value: _selectedBodyType,
                  items: _bodyTypes,
                  onChanged: (value) =>
                      setState(() => _selectedBodyType = value!),
                ),
                const SizedBox(height: 24),

                // Specifications
                _buildSectionTitle('Specifications'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _seatsController,
                        label: 'Seats',
                        icon: Icons.event_seat,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Required';
                          final seats = int.tryParse(value!);
                          if (seats == null || seats < 2 || seats > 20) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _doorsController,
                        label: 'Doors',
                        icon: Icons.door_front_door,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isEmpty ?? true) return 'Required';
                          final doors = int.tryParse(value!);
                          if (doors == null || doors < 2 || doors > 6) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Transmission',
                  value: _selectedTransmission,
                  items: _transmissions,
                  onChanged: (value) =>
                      setState(() => _selectedTransmission = value!),
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Fuel Type',
                  value: _selectedFuelType,
                  items: _fuelTypes,
                  onChanged: (value) =>
                      setState(() => _selectedFuelType = value!),
                ),
                const SizedBox(height: 24),

                // Pricing
                _buildSectionTitle('Pricing (DZD)'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _price1DayController,
                  label: '1 Day Price',
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  hint: 'e.g., 5000',
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Required';
                    if (int.tryParse(value!) == null) return 'Invalid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _price3DaysController,
                  label: '3 Days Price (Optional)',
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  hint: 'Leave empty to use 1-day price',
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _price7DaysController,
                  label: '7 Days Price (Optional)',
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  hint: 'Leave empty to use 1-day price',
                ),
                const SizedBox(height: 24),

                // Status
                _buildSectionTitle('Availability'),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Status',
                  value: _selectedStatus,
                  items: _statuses,
                  onChanged: (value) =>
                      setState(() => _selectedStatus = value!),
                ),
                const SizedBox(height: 24),

                // Description
                _buildSectionTitle('Description'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Description (Optional)',
                  icon: Icons.description,
                  maxLines: 4,
                  hint: 'Add any additional details about the car',
                ),
                const SizedBox(height: 24),

                // Image URL
                _buildSectionTitle('Image'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _imageUrlController,
                  label: 'Image URL (Optional)',
                  icon: Icons.image,
                  hint: 'https://example.com/car-image.jpg',
                ),
                const SizedBox(height: 8),
                Text(
                  'For now, provide a direct image URL. This will be set as the main image.',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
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
      style: const TextStyle(
        color: AppColors.textPrimary,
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
      style: const TextStyle(color: AppColors.textPrimary),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: TextStyle(
          color: AppColors.textSecondary.withValues(alpha: 0.5),
          fontSize: 14,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: AppColors.surfaceVariant,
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
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surfaceVariant,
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
      dropdownColor: AppColors.surfaceVariant,
      style: const TextStyle(color: AppColors.textPrimary),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item, style: const TextStyle(fontSize: 14)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
