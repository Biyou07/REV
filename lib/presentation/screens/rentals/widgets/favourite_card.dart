import 'package:flutter/material.dart';
import '../../../../../domain/entities/rental.dart';
import 'action_button.dart';
import 'package:intl/intl.dart';

class FavouriteCarCard extends StatelessWidget {
  final Rental rental;
  final double scale;
  final VoidCallback onFavouriteTap;

  
  const FavouriteCarCard({
    super.key ,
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
