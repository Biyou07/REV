import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';
import 'home_car_card_controller.dart';

class HomeCarSectionController {
  static Widget buildCarSection({
    required BuildContext context,
    required HomeDataCubit cubit,
    required String title,
    required String categoryKey,
  }) {
    return BlocBuilder<HomeDataCubit, HomeDataState>(
      builder: (context, state) {
        final cars = state.getCars(categoryKey);
    if (cars.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
                  return HomeCarCardController.buildCarCard(context, car);
            },
          ),
        ),
      ],
        );
      },
    );
  }
}