import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/simple_label_style.dart';

class SearchForm extends StatelessWidget {
  final TextEditingController leavingFromController;
  final TextEditingController goingToController;
  final GlobalKey<FormState> formKey;
  final bool isSearching;
  final VoidCallback onSearch;
  final String? Function(String?)? leavingValidator;
  final String? Function(String?)? goingValidator;
  final VoidCallback? onFieldsChanged;

  const SearchForm({
    super.key,
    required this.leavingFromController,
    required this.goingToController,
    required this.formKey,
    required this.isSearching,
    required this.onSearch,
    this.leavingValidator,
    this.goingValidator,
    this.onFieldsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceDark,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('LEAVING FROM', style: simpleLabelStyle),
              const SizedBox(height: 6),
              TextFormField(
                controller: leavingFromController,
                validator: leavingValidator,
                onChanged: (_) => onFieldsChanged?.call(),
                decoration: const InputDecoration(
                  hintText: 'City, street, or station',
                  prefixIcon: Icon(
                    Icons.my_location,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const Text('GOING TO', style: simpleLabelStyle),
              const SizedBox(height: 6),
              TextFormField(
                controller: goingToController,
                validator: goingValidator,
                onChanged: (_) => onFieldsChanged?.call(),
                decoration: const InputDecoration(
                  hintText: 'Enter your destination',
                  prefixIcon: Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isSearching ? null : onSearch,
                  icon: const Icon(Icons.search),
                  label: Text(
                    isSearching ? 'Searching...' : 'Search Rides',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
