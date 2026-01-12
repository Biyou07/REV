import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../Bloc/car_details_cubit/car_details_cubit.dart';
import '../../../../Bloc/car_details_cubit/car_details_state.dart';

class CarSpecsGrid extends StatelessWidget {
  const CarSpecsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarDetailsCubit, CarDetailsState>(
      builder: (context, state) {
        final cubit = context.read<CarDetailsCubit>();
        final specs = cubit.getCarSpecs();
        final car = state.carDetails;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF7A3BE6), width: 1),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              // Row 1: Year & Category
              _buildSpecRow(
                context,
                Icons.calendar_today,
                AppLocalizations.of(context)!.year,
                car?.year?.toString() ??
                    AppLocalizations.of(context)!.notAvailable,
                Icons.category,
                AppLocalizations.of(context)!.category,
                car?.category ?? AppLocalizations.of(context)!.notAvailable,
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: const Color(0xFF7A3BE6)),
              const SizedBox(height: 16),

              // Row 2: Body Type & Transmission
              _buildSpecRow(
                context,
                Icons.directions_car,
                AppLocalizations.of(context)!.bodyType,
                car?.type ?? AppLocalizations.of(context)!.notAvailable,
                Icons.settings,
                AppLocalizations.of(context)!.transmission,
                specs['Transmission'] ??
                    AppLocalizations.of(context)!.notAvailable,
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: const Color(0xFF7A3BE6)),
              const SizedBox(height: 16),

              // Row 3: Fuel Type & Color
              _buildSpecRow(
                context,
                Icons.local_gas_station,
                AppLocalizations.of(context)!.fuelTypeAttr,
                specs['Fuel Type'] ??
                    AppLocalizations.of(context)!.notAvailable,
                Icons.palette,
                AppLocalizations.of(context)!.color,
                specs['Color'] ?? AppLocalizations.of(context)!.notAvailable,
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: const Color(0xFF7A3BE6)),
              const SizedBox(height: 16),

              // Row 4: Seats & Doors
              _buildSpecRow(
                context,
                Icons.event_seat,
                AppLocalizations.of(context)!.seats,
                specs['Seats'] ?? AppLocalizations.of(context)!.notAvailable,
                Icons.door_front_door,
                AppLocalizations.of(context)!.doors,
                specs['Doors'] ?? AppLocalizations.of(context)!.notAvailable,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpecRow(
    BuildContext context,
    IconData icon1,
    String? label1,
    String value1,
    IconData icon2,
    String? label2,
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

  Widget _buildSpecItem(IconData icon, String? label, String value) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Column(
          children: [
            if (label != null)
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
              )
            else
              Icon(icon, color: theme.colorScheme.onSurface, size: 20),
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
