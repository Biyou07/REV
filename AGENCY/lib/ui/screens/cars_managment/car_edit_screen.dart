```
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../BLOC/cars/cars_cubit.dart';
import '../../../BLOC/cars/cars_state.dart';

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
  late TextEditingController _imageUrlController;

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

    // Get image URL from images array
    String imageUrl = '';
    final images = widget.car['images'];
    if (images != null && images is List && images.isNotEmpty) {
      final mainImage = images.firstWhere(
        (img) => img['is_main'] == true,
        orElse: () => images.first,
      );
      imageUrl = mainImage['image_url'] ?? '';
    }
    _imageUrlController = TextEditingController(text: imageUrl);

    _selectedCategory = widget.car['category'] ?? 'daily commute';
    _selectedBodyType = widget.car['body_type'] ?? 'sedan';
    _selectedStatus = widget.car['availability_status'] ?? 'available';
    _selectedTransmission = widget.car['transmission'] ?? 'automatic';
    _selectedFuelType = widget.car['fuel_type'] ?? 'gasoline';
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
    _imageUrlController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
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
      };

      // Call CarsCubit to update the car
      context.read<CarsCubit>().updateCar(widget.car['id'], carData);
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
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Edit Car',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.check, color: AppColors.primary),
              label: const Text(
                'Save',
                style: TextStyle(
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
                _buildSectionTitle('Basic Information'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _brandController,
                  label: 'Brand',
                  icon: Icons.directions_car,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter brand';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _modelController,
                  label: 'Model',
                  icon: Icons.car_rental,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter model';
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
                        label: 'Year',
                        icon: Icons.calendar_today,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          final year = int.tryParse(value);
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
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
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
                  label: 'License Plate',
                  icon: Icons.badge,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'License plate is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Category',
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
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Body Type',
                  value: _selectedBodyType,
                  items: [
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
                  ],
                  onChanged: (value) {
                    setState(() => _selectedBodyType = value!);
                  },
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Status',
                  value: _selectedStatus,
                  items: ['available', 'rented', 'maintenance', 'reserved'],
                  onChanged: (value) {
                    setState(() => _selectedStatus = value!);
                  },
                ),
                const SizedBox(height: 24),

                // Pricing Section
                _buildSectionTitle('Pricing'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _priceController,
                  label: 'Price Per Day (DZD)',
                  icon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter price';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Invalid price';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Description Section
                _buildSectionTitle('Description'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  icon: Icons.description,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),

                // Image URL Section
                _buildSectionTitle('Image'),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _imageUrlController,
                  label: 'Image URL',
                  icon: Icons.image,
                ),
                const SizedBox(height: 24),

                // Specifications Section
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
                          if (value == null || value.isEmpty) {
                            return 'Required';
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
                          if (value == null || value.isEmpty) {
                            return 'Required';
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
                  items: ['automatic', 'manual'],
                  onChanged: (value) {
                    setState(() => _selectedTransmission = value!);
                  },
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Fuel Type',
                  value: _selectedFuelType,
                  items: ['gasoline', 'diesel', 'electric', 'hybrid'],
                  onChanged: (value) {
                    setState(() => _selectedFuelType = value!);
                  },
                ),
                const SizedBox(height: 32),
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
      style: const TextStyle(
        color: AppColors.textPrimary,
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
      style: const TextStyle(color: AppColors.textPrimary),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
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
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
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
        color: AppColors.surfaceVariant,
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
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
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
}
