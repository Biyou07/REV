import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';
import 'checkout.dart';
import '../widgets/car_image_hero.dart.dart';
import '../widgets/car_specs_grid.dart';
import '../widgets/provider_info_card.dart';
import '../widgets/description_section.dart';
import '../widgets/price_section.dart';

class CarDetailsScreen extends StatelessWidget {
  final Rental rental;
  final String heroTag;

  const CarDetailsScreen({
    super.key,
    required this.rental,
    this.heroTag = 'rental',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarDetailsCubit(
        rental: rental,
        rentalCubit: context.read<RentalCubit>(),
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
                    background: CarImageHero(
                      rental: rental,
                      heroTag: heroTag,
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
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.black26,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.favorite_border,
                            color: Colors.white, size: 20),
                      ),
                      onPressed: () {
                        context.read<RentalCubit>().toggleFavorite(rental.id);
                      },
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            rental.title,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                rental.rating.toString(),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const CarSpecsGrid(),
                      const SizedBox(height: 24),
                      ProviderInfoCard(rental: rental),
                      const SizedBox(height: 24),
                      const DescriptionSection(),
                      const SizedBox(height: 24),
                      PriceSection(),
                      const SizedBox(height: 32),
                      _buildContinueButton(context, rental, heroTag),
                      const SizedBox(height: 20),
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
      BuildContext context, Rental rental, String heroTag) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        final cubit = context.read<CarDetailsCubit>();
        final l10n = AppLocalizations.of(context)!;

        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CheckoutScreen(
                    carTitle: rental.title,
                    imageAsset: rental.imageAsset,
                    baseRatePerDay: cubit.calculateDailyRate(),
                    heroTag: '$heroTag-${rental.id}',
                    provider: rental.provider,
                    rating: rental.rating,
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