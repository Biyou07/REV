import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../routes/app_routes.dart';
import 'widgets/car_card.dart';
import 'widgets/car_filter_chip.dart';
import 'widgets/empty_state.dart';
import 'widgets/status_badge.dart';

class CarManagementScreen extends StatefulWidget {
  const CarManagementScreen({super.key});

  @override
  State<CarManagementScreen> createState() => _CarManagementScreenState();
}

class _CarManagementScreenState extends State<CarManagementScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _selectedType = 'All';
  String _selectedStatus = 'All';
  bool _isSearchExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  List<Map<String, dynamic>> _cars = [];
  bool _isLoading = true;

  int _currentBottomNavIndex = 0; // Add this variable to track bottom nav index

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _loadCarsData();
  }

  Future<void> _loadCarsData() async {
    try {
      final String response = await rootBundle.loadString(
        'assets/data/cars_data.json',
      );
      final List<dynamic> data = json.decode(response);
      setState(() {
        _cars = data.map((car) => car as Map<String, dynamic>).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading cars data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredCars {
    return _cars.where((car) {
      final matchesSearch = car['name'].toString().toLowerCase().contains(
        _searchController.text.toLowerCase(),
      );
      final matchesType =
          _selectedType == 'All' || car['type'] == _selectedType;
      final matchesStatus =
          _selectedStatus == 'All' || car['status'] == _selectedStatus;
      return matchesSearch && matchesType && matchesStatus;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchExpanded = !_isSearchExpanded;
      if (_isSearchExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _searchController.clear();
        _selectedType = 'All';
        _selectedStatus = 'All';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textPrimary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Car Management',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: false,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: AppColors.textPrimary.withValues(alpha: 0.12),
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: _currentBottomNavIndex,
        ), // Add bottom nav
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(_isSearchExpanded ? 180 : 70),
        child: AnimatedBuilder(
          animation: _expandAnimation,
          builder: (context, child) {
            return AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              shadowColor: Colors.transparent,
              foregroundColor: AppColors.textPrimary,
              automaticallyImplyLeading:
                  false, // Add this line to remove back button
              toolbarHeight: 70 + (110 * _expandAnimation.value),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  height: 1,
                  color: AppColors.textPrimary.withValues(alpha: 0.12),
                ),
              ),
              flexibleSpace: SafeArea(
                child: Container(
                  color: AppColors.surface,
                  child: Column(
                    children: [
                      // Top Bar with Title, Search Icon, Add New Car
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Text(
                              AppLocalizations.of(context)!.carManagement,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Icon(
                                _isSearchExpanded ? Icons.close : Icons.search,
                                color: AppColors.primary,
                              ),
                              onPressed: _toggleSearch,
                              tooltip: AppLocalizations.of(context)!.searchCars,
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                              ),
                              onPressed: () async {
                                final newCar = await Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.carAdd);

                                if (newCar != null &&
                                    newCar is Map<String, dynamic>) {
                                  setState(() {
                                    _cars.add(newCar);
                                  });
                                }
                              },
                              tooltip: AppLocalizations.of(context)!.addCar,
                            ),
                          ],
                        ),
                      ),

                      // Expandable Search and Filter Section
                      if (_expandAnimation.value > 0)
                        Opacity(
                          opacity: _expandAnimation.value,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Column(
                              children: [
                                TextField(
                                  controller: _searchController,
                                  onChanged: (_) => setState(() {}),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: AppLocalizations.of(context)!
                                        .searchCars,
                                    hintStyle: TextStyle(
                                      color: AppColors.textSecondary.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      color: AppColors.primary,
                                    ),
                                    suffixIcon:
                                        _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.clear,
                                              color: AppColors.textSecondary,
                                            ),
                                            onPressed: () {
                                              _searchController.clear();
                                              setState(() {});
                                            },
                                          )
                                        : null,
                                    filled: true,
                                    fillColor: AppColors.surfaceVariant,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                    Expanded(
                                      child: CarFilterChip(
                                        label: AppLocalizations.of(context)!.type,
                                        value: _selectedType,
                                        options: const [
                                          'All',
                                          'Sedan',
                                          'SUV',
                                          'Truck',
                                          'Van',
                                        ],
                                        onChanged: (value) => setState(
                                          () => _selectedType = value,
                                        ),
                                        labelBuilder: (val) =>
                                            _getLocalizedType(context, val),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: CarFilterChip(
                                        label: AppLocalizations.of(context)!.status,
                                        value: _selectedStatus,
                                        options: const [
                                          'All',
                                          'Available',
                                          'Rented',
                                          'Maintenance',
                                          'Reserved',
                                        ],
                                        onChanged: (value) => setState(
                                          () => _selectedStatus = value,
                                        ),
                                        labelBuilder: (val) =>
                                            _getLocalizedStatus(context, val),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Results Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.carsFound(_filteredCars.length),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Car List
          Expanded(
          Expanded(
            child: _filteredCars.isEmpty
                ? const EmptyCarListState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredCars.length,
                    itemBuilder: (context, index) {
                      final car = _filteredCars[index];
                      return CarCard(
                        car: car,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/car-view',
                            arguments: car,
                          );
                        },
                        onEdit: () async {
                            final result = await Navigator.pushNamed(
                              context,
                              '/car-edit',
                              arguments: car,
                            );
                            if (result != null) {
                              setState(() {
                                // Update the car in the list
                                final index = _cars.indexWhere(
                                  (c) => c['id'] == car['id'],
                                );
                                if (index != -1) {
                                  _cars[index] = result as Map<String, dynamic>;
                                }
                              });
                            }
                        },
                        onDelete: () {
                          _showDeleteDialog(car);
                        },
                        onLongPress: () => _showStatusChangeDialog(car),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentBottomNavIndex,
      ), // Add bottom nav here
    );
  }



  void _showStatusChangeDialog(Map<String, dynamic> car) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)!.changeStatus,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!
                  .changeStatusFor(car['name']),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ...['Available', 'Rented', 'Maintenance', 'Reserved'].map((status) {
              final isCurrentStatus = car['status'] == status;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isCurrentStatus
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: CarStatusBadge.getColor(status),
                ),
                title: Text(
                  _getLocalizedStatus(context, status),
                  style: TextStyle(
                    color: isCurrentStatus
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight: isCurrentStatus
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                onTap: () {
                  setState(() {
                    car['status'] = status;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          AppLocalizations.of(context)!.statusUpdateSuccess),
                      backgroundColor: _getStatusColor(status),
                    ),
                  );
                },
              );
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ],
      ),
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
      case 'All':
        return AppLocalizations.of(context)!.allCars;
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
      case 'All':
        return AppLocalizations.of(context)!.allCars;
      default:
        return status;
    }
  }

  void _showDeleteDialog(Map<String, dynamic> car) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)!.deleteCar,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          AppLocalizations.of(context)!.deleteCarConfirmation,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _cars.removeWhere((c) => c['id'] == car['id']);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!.carDeletedSuccess),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(AppLocalizations.of(context)!.deleteCar),
          ),
        ],
      ),
    );
  }
}

