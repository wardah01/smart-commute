import 'package:flutter/material.dart';
import 'package:smart_commute/models/vehicle_model.dart';
import 'package:smart_commute/theme/app_colors.dart';

class PostRideVehicleSelector extends StatelessWidget {
  final List<VehicleModel> vehicles;
  final VehicleModel selectedVehicle;
  final VoidCallback onAddCar;
  final VoidCallback onSwitchCars;

  const PostRideVehicleSelector({
    super.key,
    required this.vehicles,
    required this.selectedVehicle,
    required this.onAddCar,
    required this.onSwitchCars,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text(
                "SELECTED VEHICLE",
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Add car',
                icon: const Icon(Icons.add_circle, color: AppColors.primary),
                onPressed: onAddCar,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${selectedVehicle.vehicleType} • ${selectedVehicle.model}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${selectedVehicle.licensePlate} • ${selectedVehicle.color}',
            style: const TextStyle(color: AppColors.secondary),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSwitchCars,
              icon: const Icon(Icons.swap_horiz),
              label: Text(
                vehicles.length > 1
                    ? 'Switch Between Cars (${vehicles.length})'
                    : 'Switch Car',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
