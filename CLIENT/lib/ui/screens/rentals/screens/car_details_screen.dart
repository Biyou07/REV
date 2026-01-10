import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';
import '../../../../Bloc/favorites_state/favorites_cubit.dart';
import '../../../../Bloc/favorites_state/favorites_state.dart';
import '../../../../data/repos/api/cars_repository_api.dart';
import '../../../../data/models/car_model.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import 'checkout.dart';
import '../widgets/car_specs_grid.dart';
import '../widgets/provider_info_card.dart';
import '../widgets/description_section.dart';
import '../widgets/price_section.dart';

class CarDetailsScreen extends StatelessWidget {
  final String carId;
  final String heroTag;

  const CarDetailsScreen({
    super.key,
    required this.carId,
    this.heroTag = 'car',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarDetailsCubit(
        carsRepository: CarsRepositoryApi(),
        favoritesCubit: context.read<FavoritesCubit>(),
      )..loadCarDetails(carId),
      child: BlocBuilder<CarDetailsCubit, CarDetailsState>(
        builder: (context, state) {
          final theme = Theme.of(context);

          // Loading State
          if (state.isLoading) {
            return Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios,
                      color: theme.colorScheme.onSurface),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: Center(
                child: CircularProgressIndicator(
                  color: theme.colorScheme.primary,
                ),
              ),
            );
          }

          // Error State
          if (state.error != null) {
            return Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios,
                      color: theme.colorScheme.onSurface),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.error!,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        context.read<CarDetailsCubit>().loadCarDetails(carId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                      ),
                      child: Text(AppLocalizations.of(context)!.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          // Success State - Car Details Loaded
          final car = state.carDetails;
          if (car == null) {
            return Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              body: Center(
                child: Text(
                  AppLocalizations.of(context)!.noCarData,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios,
                    color: theme.colorScheme.onSurface),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                BlocBuilder<FavoritesCubit, FavoritesState>(
                  builder: (context, favState) {
                    final isFav =
                        context.read<FavoritesCubit>().isFavorite(carId);
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : theme.colorScheme.onSurface,
                      ),
                      onPressed: () {
                        context.read<FavoritesCubit>().toggleFavorite(carId);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isFav
                                ? AppLocalizations.of(context)!
                                    .removedFromFavorites
                                : AppLocalizations.of(context)!
                                    .addedToFavorites),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            body: CustomScrollView(
              slivers: [
                // Car Images Gallery (Scrollable)
                SliverToBoxAdapter(
                  child: _CarImagesGallery(
                    car: car,
                    heroTag: heroTag,
                  ),
                ),

                // Car Title
                SliverToBoxAdapter(
                  child: Container(
                    width: double.infinity,
                    color: theme.colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      '${car.brand} ${car.model}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // Car Details Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Specs Grid
                        const CarSpecsGrid(),
                        const SizedBox(height: 24),

                        // Provider Info
                        ProviderInfoCard(
                          agencyName: car.agencyName,
                          rating: car.averageRating,
                          reviewsCount: car.reviewsCount,
                        ),
                        const SizedBox(height: 24),

                        // Description
                        const DescriptionSection(),
                        const SizedBox(height: 32),

                        // Price
                        const PriceSection(),
                        const SizedBox(height: 24),

                        // Continue Button
                        _buildContinueButton(context, car),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
          );
        },
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context, car) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        final cubit = context.read<CarDetailsCubit>();
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CheckoutScreen(
                    carId: carId, // Pass car ID
                    carTitle: '${car.brand} ${car.model}',
                    imageAsset: car.mainImage,
                    baseRatePerDay: cubit.calculateDailyRate(),
                    heroTag: '$heroTag-$carId',
                    provider: car.agencyName,
                    rating: car.averageRating,
                    availablePickupLocations: car.availablePickupLocations,
                    availableReturnLocations: car.availableReturnLocations,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7A3BE6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.continueButton,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Car Images Gallery Widget - Displays scrollable car images
class _CarImagesGallery extends StatefulWidget {
  final CarDetails car;
  final String heroTag;

  const _CarImagesGallery({
    required this.car,
    required this.heroTag,
  });

  @override
  State<_CarImagesGallery> createState() => _CarImagesGalleryState();
}

class _CarImagesGalleryState extends State<_CarImagesGallery> {
  late PageController _pageController;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final images = widget.car.getAllImages();

    if (images.isEmpty) {
      return Container(
        height: 300,
        color: theme.colorScheme.surfaceVariant,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car,
              size: 80,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.24),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.imageNotAvailable,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        // Image PageView
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemCount: images.length,
            itemBuilder: (context, index) {
              return Hero(
                tag: '${widget.heroTag}-${index}',
                child: Image.network(
                  images[index],
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 300,
                      color: theme.colorScheme.surfaceVariant,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported_outlined,
                            size: 60,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.24),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Image failed to load',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),

        // Image counter and dots at the bottom
        if (images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Dots indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < images.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentImageIndex == i ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentImageIndex == i
                              ? theme.colorScheme.primary
                              : Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                // Image counter
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_currentImageIndex + 1}/${images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}