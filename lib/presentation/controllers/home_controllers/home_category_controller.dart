import 'package:flutter/material.dart';
import '../../../Bloc/home_data_cubit.dart';
import '../../../Bloc/home_data_state.dart';
import '../../../../core/constants/constants.dart';

class HomeCategoryController {
  static Widget buildCategorySection(HomeDataCubit cubit, HomeDataState state) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        itemCount: 4,
        itemBuilder: (context, index) {
          final cat = ['all', 'events', 'family', 'vacation'][index];
          final isSelected = state.selectedCategory == cat;
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => cubit.selectCategory(cat),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.pureWhite : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.directions_car,
                        color: isSelected
                            ? AppColors.pureBlack
                            : AppColors.pureWhite,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.pureBlack
                              : AppColors.pureWhite,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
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
