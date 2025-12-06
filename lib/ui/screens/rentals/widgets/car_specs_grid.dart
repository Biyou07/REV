import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart'; 
import '../../../../Bloc/car_details_cubit/car_details_state.dart';

class CarSpecsGrid extends StatelessWidget {
  const CarSpecsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        if (state.car == null) return const SizedBox.shrink();
        
        final cubit = context.read<CarDetailsCubit>();
        final specs = cubit.getCarSpecs();
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF7A3BE6), width: 1),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              _buildSpecRow(
                Icons.settings,
                'Transmission',
                specs['Transmission'] ?? 'N/A',
                Icons.event_seat,
                'Seats',
                specs['Seats'] ?? 'N/A',
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: const Color(0xFF7A3BE6)),
              const SizedBox(height: 16),
              _buildSpecRow(
                Icons.local_gas_station,
                'Fuel Type',
                specs['Fuel Type'] ?? 'N/A',
                Icons.door_front_door,
                'Doors',
                specs['Doors'] ?? 'N/A',
              ),
              if (specs['color'] != null && specs['color'] != 'N/A') ...[
                const SizedBox(height: 16),
                Container(height: 1, color: const Color(0xFF7A3BE6)),
                const SizedBox(height: 16),
                _buildSpecRow(
                  Icons.color_lens,
                  'color',
                  specs['color']!,
                  Icons.category,
                  'type',
                  specs['type']!,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpecRow(
    IconData icon1,
    String label1,
    String value1,
    IconData icon2,
    String label2,
    String value2,
  ) {
    return Row(
      children: [
        Expanded(child: _buildSpecItem(icon1, label1, value1)),
        Container(width: 1, height: 40, color: const Color(0xFF7A3BE6)),
        Expanded(child: _buildSpecItem(icon2, label2, value2)),
      ],
    );
  }

  Widget _buildSpecItem(IconData icon, String label, String value) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: theme.colorScheme.onSurface, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
    );
  }
}