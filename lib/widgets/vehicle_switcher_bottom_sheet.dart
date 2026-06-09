import 'package:flutter/material.dart';
import 'package:smart_commute/models/vehicle_model.dart';
import 'package:smart_commute/theme/app_colors.dart';

Future<String?> showVehicleSwitcherBottomSheet({
  required BuildContext context,
  required List<VehicleModel> vehicles,
  required String initialVehicleId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      String activeVehicleId = initialVehicleId;

      return StatefulBuilder(
        builder: (context, setModalState) {
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.overlayDark,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Switch Car',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount: vehicles.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final vehicle = vehicles[index];
                          final String tileId = vehicle.id ?? 'vehicle_$index';
                          final bool isSelected = tileId == activeVehicleId;

                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.overlayDark,
                              ),
                            ),
                            leading: const Icon(
                              Icons.directions_car,
                              color: AppColors.secondary,
                            ),
                            title: Text(
                              '${vehicle.vehicleType} • ${vehicle.model}',
                            ),
                            subtitle: Text(
                              '${vehicle.licensePlate} • ${vehicle.color} • ${vehicle.totalSeats} seats',
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                  )
                                : null,
                            onTap: () {
                              setModalState(() {
                                activeVehicleId = tileId;
                              });
                              Navigator.pop(context, tileId);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    },
  );
}
