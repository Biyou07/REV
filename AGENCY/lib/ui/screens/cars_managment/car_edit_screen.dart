import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';

class CarEditScreen extends StatefulWidget {
  final Map<String, dynamic> car;

  const CarEditScreen({super.key, required this.car});

  @override
  State<CarEditScreen> createState() => _CarEditScreenState();
}

class _CarEditScreenState extends State<CarEditScreen> {
  late TextEditingController _nameController;
  late TextEditingController _yearController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late TextEditingController _seatsController;
  late TextEditingController _doorsController;
  late TextEditingController _imageUrlController;

  late String _selectedType;
  late String _selectedStatus;
  late String _selectedTransmission;
  late String _selectedFuelType;
  late bool _hasAirConditioning;
  late bool _hasGPS;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final pricing = widget.car['pricing'] as Map<String, dynamic>;
    final specs = widget.car['specs'] as Map<String, dynamic>;

    _nameController = TextEditingController(text: widget.car['name']);
    _yearController = TextEditingController(text: '${widget.car['year']}');
    _priceController = TextEditingController(text: '${pricing['pricePerDay']}');
    _descriptionController = TextEditingController(
      text: widget.car['description'] ?? '',
    );
    _seatsController = TextEditingController(text: '${specs['seats']}');
    _doorsController = TextEditingController(text: '${specs['doors']}');
    _imageUrlController = TextEditingController(
      text: widget.car['imageUrl'] ?? '',
    );

    _selectedType = widget.car['type'];
    _selectedStatus = widget.car['status'];
    _selectedTransmission = specs['transmission'];
    _selectedFuelType = specs['fuelType'];
    _hasAirConditioning = specs['airConditioning'];
    _hasGPS = specs['gps'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _yearController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _seatsController.dispose();
    _doorsController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      // Update the car data
      widget.car['name'] = _nameController.text;
      widget.car['year'] = int.parse(_yearController.text);
      widget.car['type'] = _selectedType;
      widget.car['status'] = _selectedStatus;
      widget.car['description'] = _descriptionController.text;
      widget.car['imageUrl'] = _imageUrlController.text;

      (widget.car['pricing'] as Map<String, dynamic>)['pricePerDay'] =
          int.parse(_priceController.text);

      final specs = widget.car['specs'] as Map<String, dynamic>;
      specs['seats'] = int.parse(_seatsController.text);
      specs['doors'] = int.parse(_doorsController.text);
      specs['transmission'] = _selectedTransmission;
      specs['fuelType'] = _selectedFuelType;
      specs['airConditioning'] = _hasAirConditioning;
      specs['gps'] = _hasGPS;

      Navigator.pop(context, widget.car);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Car updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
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
                controller: _nameController,
                label: 'Car Name',
                icon: Icons.directions_car,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter car name';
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
                        if (year == null || year < 1900 || year > 2100) {
                          return 'Invalid year';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDropdown(
                      label: 'Type',
                      value: _selectedType,
                      items: ['Sedan', 'SUV', 'Truck', 'Van'],
                      onChanged: (value) {
                        setState(() => _selectedType = value!);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Status',
                value: _selectedStatus,
                items: ['Available', 'Rented', 'Maintenance', 'Reserved'],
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
                label: 'Price Per Day (\$)',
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
                items: ['Automatic', 'Manual'],
                onChanged: (value) {
                  setState(() => _selectedTransmission = value!);
                },
              ),
              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Fuel Type',
                value: _selectedFuelType,
                items: ['Gasoline', 'Diesel', 'Electric', 'Hybrid'],
                onChanged: (value) {
                  setState(() => _selectedFuelType = value!);
                },
              ),
              const SizedBox(height: 24),

              // Features Section
              _buildSectionTitle('Features'),
              const SizedBox(height: 16),
              _buildSwitchTile(
                title: 'Air Conditioning',
                subtitle: 'Climate control system',
                icon: Icons.ac_unit,
                value: _hasAirConditioning,
                onChanged: (value) {
                  setState(() => _hasAirConditioning = value);
                },
              ),
              const SizedBox(height: 12),
              _buildSwitchTile(
                title: 'GPS Navigation',
                subtitle: 'Built-in navigation system',
                icon: Icons.location_on,
                value: _hasGPS,
                onChanged: (value) {
                  setState(() => _hasGPS = value);
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
      ), // Add bottom nav bar here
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
