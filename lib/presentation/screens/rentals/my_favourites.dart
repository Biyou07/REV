import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../Bloc/rental_cubit.dart';
import '../../../../Bloc/rental_state.dart';
import '../../widgets/app_bottom_nav.dart';
import './widgets/favourite_card.dart' ;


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
          final favoriteRentals = state.favoriteRentals;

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
                    return FavouriteCarCard(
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



