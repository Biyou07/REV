import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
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
            SliverToBoxAdapter(
              child: CarImageHero(
                rental: rental,
                heroTag: heroTag,
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                color: theme.colorScheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  rental.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CarSpecsGrid(),
                    const SizedBox(height: 24),
                    ProviderInfoCard(rental: rental),
                    const SizedBox(height: 24),
                    const DescriptionSection(),
                    const SizedBox(height: 32),
                    const PriceSection(),
                    const SizedBox(height: 24),
                    _buildContinueButton(context),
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

  Widget _buildContinueButton(BuildContext context) {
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
              'Continue',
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