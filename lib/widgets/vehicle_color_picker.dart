import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';

class VehicleColorPicker extends StatelessWidget {
  final String selectedColor;
  final Function(String) onColorSelected;

  final Map<String, Color> colorOptions = {
    "Solid White": const Color(0xFFFFFFFF), // Standard Suzuki/Toyota
    " Black": const Color(0xFF0C0C0C), // Toyota/Honda Metallic Black
    " Grey": const Color(0xFF4B4C4E), // Iconic Corolla/Civic Grey
    "Silky Silver": const Color(0xFFC0C0C0), // Classic Pak Suzuki Silver
    " Blue": const Color(0xFF003399), // Fortuner/Civic Deep Blue
    " Red": const Color(0xFFB22222), // Swift/City Signature Red
    "Mineral Grey": const Color(0xFF707070), // Modern Changan/Suzuki Shade
    "Lunar Silver": const Color(0xFFD3D3D3), // Light Metallic (Alsvin/City)
  };

  VehicleColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Using ClampingScrollPhysics to prevent conflict with vertical scroll
      physics: const ClampingScrollPhysics(),
      child: Row(
        children: colorOptions.entries.map((entry) {
          final bool isSelected = selectedColor == entry.key;

          return Padding(
            padding: const EdgeInsets.only(right: 16.0), // "No-Line" spacing
            child: GestureDetector(
              onTap: () => onColorSelected(entry.key),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: entry.value,

                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.overlayDarkSoft,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color: entry.key == "Frost White"
                                ? AppColors.accentOnLight
                                : AppColors.textDark,
                            size: 20,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.key,
                    style: TextStyle(
                      fontFamily: 'Manrope', // Editorial Clarity
                      fontSize: 10,
                      color: isSelected
                        ? AppColors.primary
                        : AppColors.textDarkSoft,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
