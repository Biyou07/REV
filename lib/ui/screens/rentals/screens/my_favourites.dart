import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../domain/entities/rental.dart';
import '../../../../Bloc/rental_state/rental_cubit.dart';
import '../../../../Bloc/rental_state/rental_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';

class MyFavouritesScreen extends StatelessWidget {
  const MyFavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: theme.colorScheme.onSurface,
            size: 20 * scale,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My favorites',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<RentalCubit, RentalState>(
        builder: (context, state) {
          final favoriteRentals = state.favoriteRentals;

          return favoriteRentals.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 80 * scale,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.24),
                      ),
                      SizedBox(height: 16 * scale),
                      Text(
                        'No favourites yet',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          fontSize: 18 * scale,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(20 * scale),
                  itemCount: favoriteRentals.length,
                  itemBuilder: (context, index) {
                    final rental = favoriteRentals[index];
                    return _FavouriteCarCard(
                      rental: rental,
                      scale: scale,
                      onFavouriteTap: () {
                        context.read<RentalCubit>().toggleFavorite(rental.id, rental: rental);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${rental.title} removed from favourites'),
                            backgroundColor: const Color(0xFFFF3B30),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    );
                  },
                );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }
}

class _FavouriteCarCard extends StatelessWidget {
  final Rental rental;
  final double scale;
  final VoidCallback onFavouriteTap;

  const _FavouriteCarCard({
    required this.rental,
    required this.scale,
    required this.onFavouriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 20 * scale),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18 * scale),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18 * scale)),
            child: Stack(
              children: [
                Hero(
                  tag: 'favourite-${rental.id}',
                  child: Image.network(
                    rental.imageAsset,
                    height: 240 * scale,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 240 * scale,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1A1A1D),
                              const Color(0xFF2D2D30),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.directions_car,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.24),
                            size: 64 * scale,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 12 * scale,
                  right: 12 * scale,
                  child: GestureDetector(
                    onTap: onFavouriteTap,
                    child: Container(
                      padding: EdgeInsets.all(8 * scale),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite,
                        color: theme.colorScheme.primary,
                        size: 24 * scale,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rental.title,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12 * scale),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${NumberFormat('#,###').format(rental.price)} DA',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: theme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 8 * scale),
                        Row(
                          children: [
                            Text(
                              rental.rating.toString(),
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4 * scale),
                            Icon(
                              Icons.star,
                              color: const Color(0xFF7A3BE6),
                              size: 18 * scale,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 16 * scale),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/car-details',
                        arguments: rental,
                      );
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text('View'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurface,
                      side: BorderSide(color: theme.colorScheme.onSurface),
                      padding: EdgeInsets.symmetric(vertical: 12 * scale),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
