import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/simple_label_style.dart';

class StopOversWidget extends StatelessWidget {
  final List<String> stopovers;

  const StopOversWidget({Key? key, required this.stopovers}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('STOPOVERS', style: simpleLabelStyle),
        const SizedBox(height: 8),
        Column(
          children: stopovers.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Icon(
                      Icons.circle_outlined,
                      size: 14,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
