import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';
import '../../../../../domain/entities/rental.dart';

class CarImageHero extends StatelessWidget {
  final Rental rental;
  final String heroTag;

  const CarImageHero({
    super.key,
    required this.rental,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          _buildHeroImage(),
          _buildBackButton(context),
          _buildFavoriteButton(),
          _buildImageIndicators(),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return Hero(
      tag: '$heroTag-${rental.id}',
      child: rental.imageAsset.startsWith('http')
          ? Image.network(
              rental.imageAsset,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(),
            )
          : Image.asset(
              rental.imageAsset,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildErrorPlaceholder(),
            ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          height: 300,
          color: theme.colorScheme.surfaceVariant,
          child: Center(
            child: Icon(
              Icons.image_not_supported,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              size: 64,
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Positioned(
      top: 50,
      left: 20,
      child: Material(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).pop(),
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.arrow_back_ios, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteButton() {
    return Positioned(
      top: 50,
      right: 20,
      child: BlocBuilder<CarDetailsCubit, CarDetailsState>(
        builder: (context, state) {
          return Material(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.read<CarDetailsCubit>().toggleFavorite(),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  state.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: state.isFavorite ? Colors.red : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageIndicators() {
    return Positioned(
      bottom: 10,
      left: 0,
      right: 0,
      child: BlocBuilder<CarDetailsCubit, CarDetailsState>(
        builder: (context, state) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Container(
                  width: 8,
                  height: 4,
                  decoration: BoxDecoration(
                    color: state.currentImageIndex == index
                        ? Colors.white
                        : Colors.white54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}