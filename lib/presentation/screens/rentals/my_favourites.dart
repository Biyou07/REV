import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/rental.dart';
import '../../../../Bloc/rental_cubit.dart';
import '../../../../Bloc/rental_state.dart';
import '../../widgets/app_bottom_nav.dart';
import 'widgets/action_button.dart';

class MyFavouritesScreen extends StatelessWidget {
  const MyFavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20 * scale),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My favorites',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<RentalCubit, RentalState>(
        builder: (context, state) {
          final favoriteRentals = state.rentals
              .where((rental) => state.favorites.contains(rental.id))
              .toList();

          return favoriteRentals.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 80 * scale,
                        color: Colors.white24,
                      ),
                      SizedBox(height: 16 * scale),
                      Text(
                        'No favourites yet',
                        style: TextStyle(
                          color: Colors.white54,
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
                        context.read<RentalCubit>().toggleFavorite(rental.id);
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
    return Container(
      margin: EdgeInsets.only(bottom: 20 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF121216),
        borderRadius: BorderRadius.circular(18 * scale),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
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
                            color: Colors.white24,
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
                        color: const Color(0xFF7A3BE6),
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
                    color: Colors.white,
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
                            color: Colors.white,
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8 * scale),
                        Row(
                          children: [
                            Text(
                              rental.rating.toString(),
                              style: TextStyle(
                                color: Colors.white,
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
                ActionButton(
                  label: 'View',
                  icon: Icons.visibility,
                  color: Colors.white,
                  textColor: Colors.white,
                  isOutlined: true,
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      '/car-details',
                      arguments: rental,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
