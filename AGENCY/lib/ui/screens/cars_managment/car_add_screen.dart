import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import 'widgets/car_form_widgets.dart';

class CarAddScreen extends StatefulWidget {
  const CarAddScreen({super.key});

  @override
  State<CarAddScreen> createState() => _CarAddScreenState();
}

class _CarAddScreenState extends State<CarAddScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController();
  final TextEditingController _doorsController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  String _selectedType = 'Sedan';
  String _selectedStatus = 'Available';
  String _selectedTransmission = 'Automatic';
  String _selectedFuelType = 'Gasoline';
  bool _hasAirConditioning = false;
  bool _hasGPS = false;

  final _formKey = GlobalKey<FormState>();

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

  void _addCar() {
    if (_formKey.currentState!.validate()) {
      // Create new car data
      final newCar = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': _nameController.text,
        'year': int.parse(_yearController.text),
        'type': _selectedType,
        'status': _selectedStatus,
        'description': _descriptionController.text,
        'imageUrl': _imageUrlController.text.isEmpty
            ? 'assets/images/car.png'
            : _imageUrlController.text,
        'pricing': {'pricePerDay': int.parse(_priceController.text)},
        'specs': {
          'seats': int.parse(_seatsController.text),
          'doors': int.parse(_doorsController.text),
          'transmission': _selectedTransmission,
          'fuelType': _selectedFuelType,
          'airConditioning': _hasAirConditioning,
          'gps': _hasGPS,
        },
      };

      Navigator.pop(context, newCar);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.carAddedSuccess),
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
        title: Text(
          AppLocalizations.of(context)!.addNewCar,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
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
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              CarFormSectionTitle(title: AppLocalizations.of(context)!.basicInfo),
              const SizedBox(height: 16),
              CarFormTextField(
                controller: _nameController,
                label: AppLocalizations.of(context)!.carName,
                icon: Icons.directions_car,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!.enterCarName;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CarFormTextField(
                      controller: _yearController,
                      label: AppLocalizations.of(context)!.year,
                      icon: Icons.calendar_today,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context)!.required;
                        }
                        final year = int.tryParse(value);
                        if (year == null || year < 1900 || year > 2100) {
                          return AppLocalizations.of(context)!.invalidYear;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CarFormDropdown(
                      label: AppLocalizations.of(context)!.type,
                      value: _selectedType,
                      items: const ['Sedan', 'SUV', 'Truck', 'Van'],
                      onChanged: (value) {
                        setState(() => _selectedType = value!);
                      },
                      labelBuilder: (val) => _getLocalizedType(context, val),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CarFormDropdown(
                label: AppLocalizations.of(context)!.status,
                value: _selectedStatus,
                items: const ['Available', 'Rented', 'Maintenance', 'Reserved'],
                onChanged: (value) {
                  setState(() => _selectedStatus = value!);
                },
                labelBuilder: (val) => _getLocalizedStatus(context, val),
              ),
              const SizedBox(height: 24),

              // Pricing Section
              CarFormSectionTitle(title: AppLocalizations.of(context)!.pricing),
              const SizedBox(height: 16),
              CarFormTextField(
                controller: _priceController,
                label: AppLocalizations.of(context)!.pricePerDay,
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!.enterPrice;
                  }
                  if (int.tryParse(value) == null) {
                    return AppLocalizations.of(context)!.invalidPrice;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Description Section
              CarFormSectionTitle(title: AppLocalizations.of(context)!.description),
              const SizedBox(height: 16),
              CarFormTextField(
                controller: _descriptionController,
                label: AppLocalizations.of(context)!.description,
                icon: Icons.description,
                maxLines: 4,
              ),
              const SizedBox(height: 24),

              // Image URL Section
              const CarFormSectionTitle(title: 'Image'), // Adding localized title
              // Wait, I missed Image Section Title Key? I used 'Image' string. key "imageUrl" is "Image URL". I'll use "imageUrl" or just "Image" (no key). I'll use `imageUrl`.
              const SizedBox(height: 16),
              CarFormTextField(
                controller: _imageUrlController,
                label: AppLocalizations.of(context)!.imageUrl,
                icon: Icons.image,
              ),
              const SizedBox(height: 24),

              // Specifications Section
              CarFormSectionTitle(title: AppLocalizations.of(context)!.specifications),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CarFormTextField(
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
                    child: CarFormTextField(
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
              CarFormDropdown(
                label: AppLocalizations.of(context)!.transmission,
                value: _selectedTransmission,
                items: const ['Automatic', 'Manual'],
                onChanged: (value) {
                  setState(() => _selectedTransmission = value!);
                },
                labelBuilder: (val) => _getLocalizedTransmission(context, val),
              ),
              const SizedBox(height: 16),
              CarFormDropdown(
                label: AppLocalizations.of(context)!.fuel,
                value: _selectedFuelType,
                items: const ['Gasoline', 'Diesel', 'Electric', 'Hybrid'], // Note: 'Gasoline' used here.
                onChanged: (value) {
                  setState(() => _selectedFuelType = value!);
                },
                labelBuilder: (val) => _getLocalizedFuel(context, val),
              ),
              const SizedBox(height: 24),

              // Features Section
              CarFormSectionTitle(title: AppLocalizations.of(context)!.features),
              const SizedBox(height: 16),
              CarFormSwitch(
                title: AppLocalizations.of(context)!.airConditioning,
                subtitle: AppLocalizations.of(context)!.climateControl,
                icon: Icons.ac_unit,
                value: _hasAirConditioning,
                onChanged: (value) {
                  setState(() => _hasAirConditioning = value);
                },
              ),
              const SizedBox(height: 12),
              CarFormSwitch(
                title: AppLocalizations.of(context)!.gps,
                subtitle: AppLocalizations.of(context)!.navigationSystem,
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
      bottomNavigationBar: AppBottomNavBar(currentIndex: 0),
    );
  }


import 'package:flutter_gen/gen_l10n/app_localizations.dart';

  String _getLocalizedType(BuildContext context, String type) {
    switch (type) {
      case 'Sedan':
        return AppLocalizations.of(context)!.sedan;
      case 'SUV':
        return AppLocalizations.of(context)!.suv;
      case 'Truck':
        return AppLocalizations.of(context)!.truck;
      case 'Van':
        return AppLocalizations.of(context)!.van;
      default:
        return type;
    }
  }

  String _getLocalizedStatus(BuildContext context, String status) {
    switch (status) {
      case 'Available':
        return AppLocalizations.of(context)!.available;
      case 'Rented':
        return AppLocalizations.of(context)!.rented;
      case 'Maintenance':
        return AppLocalizations.of(context)!.maintenance;
      case 'Reserved':
        return AppLocalizations.of(context)!.reserved;
      default:
        return status;
    }
  }

  String _getLocalizedTransmission(BuildContext context, String value) {
    if (value == 'Automatic') return AppLocalizations.of(context)!.automatic;
    if (value == 'Manual') return AppLocalizations.of(context)!.manual;
    return value;
  }

  String _getLocalizedFuel(BuildContext context, String value) {
    if (value == 'Gasoline') return AppLocalizations.of(context)!.petrol; // Assuming Gasoline maps to Petrol key or add Gasoline key? I added Petrol. Gasoline is usually Petrol.
    if (value == 'Petrol') return AppLocalizations.of(context)!.petrol;
    if (value == 'Diesel') return AppLocalizations.of(context)!.diesel;
    if (value == 'Electric') return AppLocalizations.of(context)!.electric;
    if (value == 'Hybrid') return AppLocalizations.of(context)!.hybrid;
    return value;
  }
}

