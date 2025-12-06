import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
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
          l10n.screenFavoritesTitle,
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
          final List<Rental> favorites = state.favorites.cast<Rental>().toList();

          if (favorites.isEmpty) {
            return Center(
              child: Text(
                l10n.noRentalsMessage, 
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16 * scale),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final Rental rental = favorites[index];
              return _FavoriteCard(rental: rental, scale: scale, l10n: l10n);
            },
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final Rental rental;
  final double scale;
  final AppLocalizations l10n;

  const _FavoriteCard({
    required this.rental,
    required this.scale,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 16 * scale),
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  rental.imageAsset,
                  width: 100 * scale,
                  height: 70 * scale,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 16 * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rental.title,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4 * scale),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${rental.price.toStringAsFixed(0)}/day',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              rental.rating.toString(),
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 14 * scale,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4 * scale),
                            Icon(
                              Icons.star,
                              color: const Color(0xFF7A3BE6),
                              size: 16 * scale,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12 * scale),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                final carId = int.tryParse(rental.id);
                if (carId != null) {
                  Navigator.of(context).pushNamed(
                    '/car-details',
                    arguments: carId,
                  );
                }
              },
              icon: Icon(Icons.visibility, size: 18 * scale),
              label: Text(l10n.viewAction),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                side: BorderSide(
                    color: theme.colorScheme.onSurface.withOpacity(0.2)),
                padding: EdgeInsets.symmetric(vertical: 10 * scale),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}