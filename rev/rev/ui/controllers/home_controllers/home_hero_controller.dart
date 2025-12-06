import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../routes/app_routes.dart'; 

class HomeHeroController {
  static Widget buildHeroSection(BuildContext context) {
    return Stack(
      children: [
        // Car Image Background
        Container(
          height: 250,
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('lib/assets/images/car.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Search Bar Overlay
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.search);
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.navbarBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 16, top: 14, bottom: 14),
                      child: Text(
                        'search anywhere',
                        style: TextStyle(
                          color: AppColors.pureWhite.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.search);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(Icons.search,
                              color: AppColors.pureWhite, size: 20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}