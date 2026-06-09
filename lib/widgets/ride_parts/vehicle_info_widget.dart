import 'package:flutter/material.dart';
import 'package:smart_commute/models/vehicle_model.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/simple_label_style.dart';

class VehicleInfoWidget extends StatelessWidget {
  final VehicleModel? vehicle;

  const VehicleInfoWidget({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    if (vehicle == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.backgroundDark.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.overlayDark,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.directions_car_outlined,
                  size: 18,
                  color: AppColors.textDarkMuted,
                ),
                const SizedBox(width: 8),
                Text('VEHICLE', style: simpleLabelStyle),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Vehicle details are unavailable for this ride.',
              style: const TextStyle(
                color: AppColors.textDarkMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.overlayDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('VEHICLE', style: simpleLabelStyle),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${vehicle!.vehicleType} • ${vehicle!.model}',
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${vehicle!.licensePlate} - ${vehicle!.color}',
            style: const TextStyle(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}
