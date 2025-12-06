import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';
import '../../../../data/datasources/local/database_service.dart';
import 'checkout.dart';
import '../widgets/car_image_hero.dart.dart';
import '../widgets/car_specs_grid.dart';
import '../widgets/provider_info_card.dart';
import '../widgets/description_section.dart';
import '../widgets/price_section.dart';

class CarDetailsScreen extends StatelessWidget {
  final int carId;
  final String heroTag;

  const CarDetailsScreen({
    super.key,
    required this.carId,
    this.heroTag = 'car',
  });

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();
    dbService.initialize();
    
    return BlocProvider(
      create: (context) => CarDetailsCubit(
        carId: carId,
        rentalCubit: context.read<RentalCubit>(),
        carRepository: dbService.cars,
        carImageRepository: dbService.carImages,
        agencyRepository: dbService.agencies,
      ),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  flexibleSpace: FlexibleSpaceBar(
                    background: const CarImageHero(
                      heroTag: 'car',
                    ),
                  ),
                  leading: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.black26,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios,
                          color: Colors.white, size: 20),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    BlocBuilder<CarDetailsCubit, CarDetailsState>(
                      builder: (context, state) {
                        return IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Colors.black26,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              state.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: state.isFavorite ? Colors.red : Colors.white,
                              size: 20,
                            ),
                          ),
                          onPressed: () {
                            context.read<CarDetailsCubit>().toggleFavorite();
                          },
                        );
                      },
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      BlocBuilder<CarDetailsCubit, CarDetailsState>(
                        builder: (context, state) {
                          if (state.isLoading) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          if (state.error != null || state.car == null) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Text(
                                  state.error ?? 'Failed to load car details',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            );
                          }

                          final car = state.car!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      car.title,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star,
                                          color: Colors.amber, size: 20),
                                      const SizedBox(width: 4),
                                      Text(
                                        car.avgRating.toStringAsFixed(1),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      if (car.numReviews > 0) ...[
                                        const SizedBox(width: 4),
                                        Text(
                                          '(${car.numReviews})',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              const CarSpecsGrid(),
                              const SizedBox(height: 24),
                              const ProviderInfoCard(),
                              const SizedBox(height: 24),
                              const DescriptionSection(),
                              const SizedBox(height: 24),
                              const PriceSection(),
                              const SizedBox(height: 32),
                              _buildContinueButton(context, carId, heroTag),
                              const SizedBox(height: 20),
                            ],
                          );
                        },
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContinueButton(
      BuildContext context, int carId, String heroTag) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        if (state.car == null) return const SizedBox.shrink();
        
        final cubit = context.read<CarDetailsCubit>();
        final l10n = AppLocalizations.of(context)!;
        final car = state.car!;
        final mainImage = state.images.isNotEmpty
            ? state.images.firstWhere(
                (img) => img.isMain,
                orElse: () => state.images.first,
              ).imageUrl
            : '';

        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CheckoutScreen(
                    carTitle: car.title,
                    imageAsset: mainImage,
                    baseRatePerDay: cubit.calculateDailyRate(),
                    heroTag: '$heroTag-$carId',
                    provider: car.agencyName ?? 'Provider',
                    rating: car.avgRating,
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
              l10n.continueLabel,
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