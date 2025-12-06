import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';

class CarImageHero extends StatelessWidget {
  final String heroTag;

  const CarImageHero({
    super.key,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        if (state.car == null || state.images.isEmpty) {
          return SizedBox(
            height: 300,
            child: _buildErrorPlaceholder(context),
          );
        }

        final currentImage = state.images[
            state.currentImageIndex.clamp(0, state.images.length - 1)];

        return SizedBox(
          height: 300,
          child: Stack(
            children: [
              _buildHeroImage(context, currentImage.imageUrl, state.car!.id),
              _buildBackButton(context),
              _buildFavoriteButton(),
              if (state.images.length > 1) _buildImageIndicators(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeroImage(BuildContext context, String imageUrl, int carId) {
    return Hero(
      tag: '$heroTag-$carId',
      child: imageUrl.startsWith('http')
          ? Image.network(
              imageUrl,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildErrorPlaceholder(context),
            )
          : Image.asset(
              imageUrl,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildErrorPlaceholder(context),
            ),
    );
  }

  Widget _buildErrorPlaceholder(BuildContext context) {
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

  Widget _buildImageIndicators(BuildContext context, CarDetailsState state) {
    return Positioned(
      bottom: 10,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          state.images.length,
          (index) => GestureDetector(
            onTap: () => context.read<CarDetailsCubit>().changeImage(index),
            child: Padding(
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
        ),
      ),
    );
  }
}