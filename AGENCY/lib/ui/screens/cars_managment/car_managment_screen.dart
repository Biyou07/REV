import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../routes/app_routes.dart';
import '../../../BLOC/cars/cars_cubit.dart';
import '../../../BLOC/cars/cars_state.dart';
import 'package:rev/generated/l10n/app_localizations.dart';

class CarManagementScreen extends StatefulWidget {
  const CarManagementScreen({super.key});

  @override
  State<CarManagementScreen> createState() => _CarManagementScreenState();
}

class _CarManagementScreenState extends State<CarManagementScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  bool _isSearchExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  int _currentBottomNavIndex = 0;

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
    // Fetch cars on init
    context.read<CarsCubit>().fetchCars();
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
        _selectedCategory = 'All';
        _selectedStatus = 'All';
      }
    });
  }

  List<Map<String, dynamic>> _filterCars(List<Map<String, dynamic>> cars) {
    return cars.where((car) {
      // Build car name from brand and model
      final carName = '${car['brand']} ${car['model']}'.toLowerCase();
      final matchesSearch = carName.contains(
        _searchController.text.toLowerCase(),
      );

      final matchesCategory =
          _selectedCategory == 'All' ||
          car['category']?.toString().toLowerCase() ==
              _selectedCategory.toLowerCase();

      final matchesStatus =
          _selectedStatus == 'All' ||
          car['availability_status']?.toString().toLowerCase() ==
              _selectedStatus.toLowerCase();

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(_isSearchExpanded ? 180 : 70),
        child: AnimatedBuilder(
          animation: _expandAnimation,
          builder: (context, child) {
            return AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              shadowColor: Colors.transparent,
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              automaticallyImplyLeading: false,
              toolbarHeight: 70 + (110 * _expandAnimation.value),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  height: 1,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
                ),
              ),
              flexibleSpace: SafeArea(
                child: Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        // Top Bar
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(context)!.myFleet,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface,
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
                                tooltip: AppLocalizations.of(context)!.search,
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: AppColors.primary,
                                ),
                                onPressed: () async {
                                  await Navigator.of(
                                    context,
                                  ).pushNamed(AppRoutes.carAdd);
                                  // Refresh after adding
                                  if (context.mounted) {
                                    context.read<CarsCubit>().fetchCars();
                                  }
                                },
                                tooltip: AppLocalizations.of(context)!.addCar,
                              ),
                            ],
                          ),
                        ),

                        // Search and Filter Section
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
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: AppLocalizations.of(context)!.searchByBrandModel,
                                      hintStyle: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.search,
                                        color: AppColors.primary,
                                      ),
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.clear,
                                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                setState(() {});
                                              },
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: Theme.of(context).colorScheme.surfaceVariant,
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
                                        child: _buildFilterChip(
                                          label: AppLocalizations.of(context)!.type,
                                          value: _selectedCategory,
                                          options: const [
                                            'All',
                                            'daily commute',
                                            'family',
                                            'business',
                                            'adventure / off-road',
                                            'vacation',
                                            'luxury / vip',
                                            'event',
                                            'airport transfer',
                                          ],
                                          onChanged: (value) => setState(
                                            () => _selectedCategory = value,
                                          ),
                                          localizedOptionBuilder: (opt) => opt,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _buildFilterChip(
                                          label: AppLocalizations.of(context)!.status,
                                          value: _selectedStatus,
                                          options: const [
                                            'All',
                                            'available',
                                            'rented',
                                            'reserved',
                                            'maintenance',
                                          ],
                                          onChanged: (value) => setState(
                                            () => _selectedStatus = value,
                                          ),
                                          localizedOptionBuilder: (opt) => opt,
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
              ),
            );
          },
        ),
      ),
      body: BlocConsumer<CarsCubit, CarsState>(
        listener: (context, state) {
          if (state is CarsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                action: SnackBarAction(
                  label: AppLocalizations.of(context)!.retry,
                  textColor: Colors.white,
                  onPressed: () => context.read<CarsCubit>().fetchCars(),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CarsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state is CarsError) {
            return _buildErrorState(state.message);
          }

          if (state is CarsLoaded) {
            final filteredCars = _filterCars(state.cars);

            return RefreshIndicator(
              onRefresh: () => context.read<CarsCubit>().refresh(),
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Text(
                            AppLocalizations.of(context)!.carsFound(filteredCars.length),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (filteredCars.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return _buildCarCard(filteredCars[index]);
                          },
                          childCount: filteredCars.length,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }

          // Initial state
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        },
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentBottomNavIndex,
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
    String Function(String)? localizedOptionBuilder,
  }) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      color: Theme.of(context).colorScheme.surfaceVariant,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value == 'All' ? label : (localizedOptionBuilder?.call(value) ?? value),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
      ),
      itemBuilder: (context) => options.map((option) {
        return PopupMenuItem<String>(
          value: option,
          child: Text(
            localizedOptionBuilder?.call(option) ?? option,
            style: TextStyle(
              color: option == value
                  ? AppColors.primary
                  : Theme.of(context).colorScheme.onSurface,
              fontWeight: option == value ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCarCard(Map<String, dynamic> car) {
    final statusColor = _getStatusColor(car['availability_status']);
    final pricing = car['pricing'] as Map<String, dynamic>? ?? {};
    final pricePerDay = pricing['1'] ?? pricing['pricePerDay'] ?? '0';

    // Get main image URL
    String? imageUrl;
    final images = car['images'];
    if (images != null && images is List && images.isNotEmpty) {
      // Find main image or use first image
      final mainImage = images.firstWhere(
        (img) => img['is_main'] == true,
        orElse: () => images.first,
      );
      imageUrl = mainImage['image_url'];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Car Image
                Expanded(
                  flex: 2,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Container(
                          height: 140,
                          width: double.infinity,
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          child: imageUrl != null
                              ? _buildCarImage(imageUrl)
                              : Icon(
                                  Icons.directions_car,
                                  size: 60,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                                ),
                        ),
                        // Status Badge
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onLongPress: () => _showStatusChangeDialog(car),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                car['availability_status'] ?? 'Unknown',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Car Details
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${car['brand']} ${car['model']}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        car['year']?.toString() ?? '',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        Icons.category_outlined,
                        car['category'] ?? 'N/A',
                      ),
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        Icons.local_gas_station_outlined,
                        car['fuel_type'] ?? 'N/A',
                      ),
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        Icons.settings_outlined,
                        car['transmission'] ?? 'N/A',
                      ),
                      const SizedBox(height: 4),
                      _buildInfoRow(Icons.badge, car['license_plate'] ?? 'N/A'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.attach_money,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$pricePerDay ${AppLocalizations.of(context)!.dzd}/day',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Action Buttons Row
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.visibility_outlined,
                    label: AppLocalizations.of(context)!.view,
                    onTap: () async {
                      await Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.carView, arguments: car);
                      if (context.mounted) {
                        context.read<CarsCubit>().fetchCars();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.edit_outlined,
                    label: AppLocalizations.of(context)!.edit,
                    onTap: () async {
                      await Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.carEdit, arguments: car);
                      if (context.mounted) {
                        context.read<CarsCubit>().fetchCars();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.delete_outline,
                    label: AppLocalizations.of(context)!.delete,
                    isDestructive: true,
                    onTap: () => _showDeleteDialog(car),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.9),
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_car_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noCarsFound,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.addFirstCar,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.of(context).pushNamed(AppRoutes.carAdd);
              if (context.mounted) {
                context.read<CarsCubit>().fetchCars();
              }
            },
            icon: const Icon(Icons.add),
            label: Text(AppLocalizations.of(context)!.addCar),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.errorLoadingCars,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.read<CarsCubit>().fetchCars(),
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.retry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'available':
        return AppColors.statusAvailable;
      case 'rented':
        return AppColors.statusRented;
      case 'reserved':
        return AppColors.statusReserved;
      case 'maintenance':
        return AppColors.statusRejected;
      default:
        return AppColors.statusCancelled;
    }
  }

  Widget _buildCarImage(String imageUrl) {
    // Check if it's a base64 image
    if (imageUrl.startsWith('data:image')) {
      try {
        // Extract base64 data after the comma
        final base64String = imageUrl.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.directions_car,
              size: 60,
              color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
            );
          },
        );
      } catch (e) {
        return Icon(
          Icons.directions_car,
          size: 60,
          color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
        );
      }
    } else {
      // Regular URL image
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.directions_car,
            size: 60,
            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
      );
    }
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isDestructive
              ? AppColors.error.withOpacity(0.1)
              : Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDestructive ? AppColors.error : AppColors.primary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isDestructive ? AppColors.error : Theme.of(context).colorScheme.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(Map<String, dynamic> car) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)!.deleteCar, // Reusing deleteCar key
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.deleteCarConfirm(car['brand'] ?? '', car['model'] ?? ''),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<CarsCubit>().deleteCar(car['id']);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.carDeletedSuccess,
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showStatusChangeDialog(Map<String, dynamic> car) {
    final currentStatus = car['availability_status'] ?? 'available';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context)!.changeStatus,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.changeStatusFor(car['brand'] ?? '', car['model'] ?? ''),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            ...['available', 'rented', 'maintenance', 'reserved'].map((status) {
              final isCurrentStatus = currentStatus.toLowerCase() == status;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isCurrentStatus
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: _getStatusColor(status),
                ),
                title: Text(
                  status,
                  style: TextStyle(
                    color: isCurrentStatus
                        ? AppColors.primary
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: isCurrentStatus
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  context.read<CarsCubit>().updateCarStatus(car['id'], status);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppLocalizations.of(context)!.statusChangedTo(status)),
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
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

}
