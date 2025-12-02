import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/constants.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../../../domain/entities/rental.dart';
import '../../../main.dart';
import '../../../Bloc/home_data_cubit.dart';
import '../../../Bloc/home_data_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeDataCubit()..loadCars(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureBlack,
      body: SafeArea(
        child: BlocBuilder<HomeDataCubit, HomeDataState>(
          builder: (context, state) {
            final cubit = context.read<HomeDataCubit>();

            return Column(
              children: [
                // Hero Section with Car Image and Search Bar
                _buildHeroSection(),

                // Category Filter Section
                _buildCategorySection(cubit, state),

                // Content Sections
                Expanded(
                  child: _buildContent(context, cubit, state),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      children: [
        // Car Image Background
        Container(
          height: 250,
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('lib/assets/images/car.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Search Bar Overlay
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.navbarBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 16, top: 14, bottom: 14),
                    child: Text(
                      'search anywhere',
                      style: TextStyle(
                        color: AppColors.pureWhite.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.search,
                            color: AppColors.pureWhite, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection(HomeDataCubit cubit, HomeDataState state) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        itemCount: 4,
        itemBuilder: (context, index) {
          final cat = ['all', 'events', 'family', 'vacation'][index];
          final isSelected = state.selectedCategory == cat;
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => cubit.selectCategory(cat),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.pureWhite : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.directions_car,
                        color: isSelected
                            ? AppColors.pureBlack
                            : AppColors.pureWhite,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.pureBlack
                              : AppColors.pureWhite,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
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
    );
  }

  Widget _buildContent(
      BuildContext context, HomeDataCubit cubit, HomeDataState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (state.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load cars',
              style: TextStyle(
                color: AppColors.pureWhite.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => cubit.loadCars(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text(
                'Retry',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    if (state.cars.isEmpty) {
      return Center(
        child: Text(
          'No cars available',
          style: TextStyle(
            color: AppColors.pureWhite.withOpacity(0.6),
            fontSize: 16,
          ),
        ),
      );
    }

    final sections = cubit.getSectionsToShow();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final section in sections) ...[
            _buildCarSection(
              context: context,
              cubit: cubit,
              title: section['title']!,
              categoryKey: section['key']!,
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 80), // Space for navbar
        ],
      ),
    );
  }

  Widget _buildCarSection({
    required BuildContext context,
    required HomeDataCubit cubit,
    required String title,
    required String categoryKey,
  }) {
    final cars = cubit.filterCarsByCategoryKey(categoryKey);
    if (cars.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
              return _buildCarCard(context, cubit, car);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCarCard(
      BuildContext context, HomeDataCubit cubit, Map<String, dynamic> car) {
    return InkWell(
      onTap: () => _navigateToCarDetails(context, cubit, car),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.pureBlack,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.navbarBackground.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                car['image_url'] as String,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 140,
                  color: AppColors.navbarBackground,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white54),
                ),
              ),
            ),
            // Car Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car['car_make']} ${car['car_model']} ${car['car_year']}',
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cubit.formatRandomPrice(car['pricing'] as List<dynamic>),
                    style: TextStyle(
                      color: AppColors.pureWhite.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        (car['reviews'] as num).toString(),
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.star,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UI Layer Methods (Navigation and Filtering)

  void _navigateToCarDetails(
      BuildContext context, HomeDataCubit cubit, Map<String, dynamic> car) {
    final rentalData = cubit.createRentalDataFromCar(car);

    final rental = Rental(
      id: rentalData['id'] as String,
      title: rentalData['title'] as String,
      status: RentalStatus.active,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 3)),
      pickupLocation: 'Downtown',
      dropoffLocation: 'Airport',
      price: rentalData['price'] as double,
      imageAsset: rentalData['imageAsset'] as String,
      provider: rentalData['provider'] as String,
      rating: rentalData['rating'] as double,
    );

    Navigator.of(context).pushNamed(AppRoutes.carDetails, arguments: rental);
  }
}
