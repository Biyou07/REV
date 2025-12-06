import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../Bloc/favorites_state/favorites_cubit.dart';
import '../../../../Bloc/favorites_state/favorites_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../../routes/app_routes.dart';

class MyFavouritesScreen extends StatelessWidget {
  const MyFavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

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
          'My Favorites',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            );
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  SizedBox(height: 16),
                  Text(
                    state.error!,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<FavoritesCubit>().loadFavorites(),
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final favorites = state.favorites;

          return favorites.isEmpty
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
                        'No favorites yet',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          fontSize: 18 * scale,
                        ),
                      ),
                      SizedBox(height: 8 * scale),
                      Text(
                        'Add cars to favorites from car details',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          fontSize: 14 * scale,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => context.read<FavoritesCubit>().loadFavorites(),
                  child: ListView.builder(
                    padding: EdgeInsets.all(20 * scale),
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final car = favorites[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 16 * scale),
                        color: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.carDetails,
                              arguments: car.id,
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: EdgeInsets.all(12 * scale),
                            child: Row(
                              children: [
                                // Car Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    car.mainImage ?? '',
                                    width: 100 * scale,
                                    height: 80 * scale,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 100 * scale,
                                        height: 80 * scale,
                                        color: theme.colorScheme.surfaceVariant,
                                        child: Icon(
                                          Icons.directions_car,
                                          color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(width: 12 * scale),
                                // Car Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${car.brand} ${car.model}',
                                        style: TextStyle(
                                          color: theme.colorScheme.onSurface,
                                          fontSize: 16 * scale,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 4 * scale),
                                      Text(
                                        '${car.price.toStringAsFixed(0)} DA / ${car.numOfDays} days',
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontSize: 14 * scale,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 4 * scale),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.star,
                                            size: 14 * scale,
                                            color: const Color(0xFFFFB800),
                                          ),
                                          SizedBox(width: 4 * scale),
                                          Text(
                                            car.avgRating.toStringAsFixed(1),
                                            style: TextStyle(
                                              color: theme.colorScheme.onSurface,
                                              fontSize: 12 * scale,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Favorite Button
                                IconButton(
                                  icon: Icon(
                                    Icons.favorite,
                                    color: Colors.red,
                                    size: 24 * scale,
                                  ),
                                  onPressed: () {
                                    context.read<FavoritesCubit>().toggleFavorite(car.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${car.brand} ${car.model} removed from favorites'),
                                        backgroundColor: const Color(0xFFFF3B30),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }
}