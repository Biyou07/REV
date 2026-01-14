import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../Bloc/favorites_state/favorites_cubit.dart';
import '../../../../Bloc/favorites_state/favorites_state.dart';
import '../../../shared_widgets/app_bottom_nav.dart';
import '../../../../routes/app_routes.dart';

class MyFavouritesScreen extends StatefulWidget {
  const MyFavouritesScreen({super.key});

  @override
  State<MyFavouritesScreen> createState() => _MyFavouritesScreenState();
}

class _MyFavouritesScreenState extends State<MyFavouritesScreen> {
  @override
  void initState() {
    super.initState();
    print('\n📱 SCREEN: MyFavouritesScreen.initState() - Loading favorites...');
    // Reload favorites when screen is displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesCubit>().loadFavorites();
    });
  }

  String _formatPrice(BuildContext context, double price, int numOfDays) {
    final localizations = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final priceStr = price.toStringAsFixed(0);
    final currency = localizations.dzd;
    final dayLabel = numOfDays == 1 ? localizations.day : localizations.days;

    if (numOfDays == 1) {
      // For singular: "/ day" / "/ jour" / "/ يوم"
      return '$priceStr $currency / $dayLabel';
    } else {
      // For plural: keep number position as before
      return locale == 'ar'
          ? '$priceStr $currency / $numOfDays $dayLabel'
          : '$priceStr $currency / $numOfDays $dayLabel';
    }
  }

  @override
  Widget build(BuildContext context) {
    print('📱 SCREEN: MyFavouritesScreen.build() called');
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
          AppLocalizations.of(context)!.myFavorites,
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
          print(
              '📱 SCREEN: FavoritesCubit state updated - Loading: ${state.isLoading}, Error: ${state.error}, Favorites count: ${state.favorites.length}');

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
                    onPressed: () =>
                        context.read<FavoritesCubit>().loadFavorites(),
                    child: Text(AppLocalizations.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          final favorites = state.favorites;

          return favorites.isEmpty
              ? RefreshIndicator(
                  onRefresh: () =>
                      context.read<FavoritesCubit>().loadFavorites(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height -
                          kToolbarHeight -
                          100,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              size: 80 * scale,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.24),
                            ),
                            SizedBox(height: 16 * scale),
                            Text(
                              AppLocalizations.of(context)!.noFavoritesYet,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                                fontSize: 18 * scale,
                              ),
                            ),
                            SizedBox(height: 8 * scale),
                            Text(
                              Localizations.localeOf(context).languageCode ==
                                      'fr'
                                  ? 'ajoutez des voitures ....'
                                  : AppLocalizations.of(context)!
                                      .addCarsToFavorites,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.4),
                                fontSize: 14 * scale,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      context.read<FavoritesCubit>().loadFavorites(),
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
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.3),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(width: 12 * scale),
                                // Car Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        _formatPrice(
                                            context, car.price, car.numOfDays),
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
                                              color:
                                                  theme.colorScheme.onSurface,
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
                                    context
                                        .read<FavoritesCubit>()
                                        .toggleFavorite(car.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            '${car.brand} ${car.model} removed from favorites'),
                                        backgroundColor:
                                            const Color(0xFFFF3B30),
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
