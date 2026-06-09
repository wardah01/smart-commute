import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/simple_label_style.dart';

class RecentSearches extends StatelessWidget {
  final List<String> items;
  final void Function(String) onTap;

  const RecentSearches({super.key, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RECENT SEARCHES',
          style: simpleLabelStyle,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 44,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: items
                  .map((search) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          label: Text(
                            search,
                            style: const TextStyle(color: AppColors.textDark),
                          ),
                          backgroundColor: AppColors.surfaceDark,
                          onPressed: () => onTap(search),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
