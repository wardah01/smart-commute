import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/vehicle_model.dart';
import 'package:smart_commute/services/auth_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/formatters.dart';
import 'package:smart_commute/widgets/custom_button.dart';
import 'package:smart_commute/widgets/vehicle_color_picker.dart';
import 'package:smart_commute/widgets/vehicle_type_card.dart';

class RegisterVehicleScreen extends StatefulWidget {
  static const String id = 'register_vehicle_screen';
  const RegisterVehicleScreen({super.key});

  @override
  State<RegisterVehicleScreen> createState() => _RegisterVehicleScreenState();
}

class _RegisterVehicleScreenState extends State<RegisterVehicleScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _selectedType = 'Sedan';
  int _seats = 4;
  String _selectedColor = "Solid White";
  bool _isLoading = false;

  final TextEditingController _seatsController = TextEditingController(
    text: "4",
  );
  final TextEditingController _carModelController = TextEditingController();
  final TextEditingController _licensePlateController = TextEditingController();

  @override
  void dispose() {
    _seatsController.dispose();
    _carModelController.dispose();
    _licensePlateController.dispose();
    super.dispose();
  }

  String? _validateCarModel(String? value) {
    final String model = value?.trim() ?? '';
    if (model.isEmpty) {
      return 'Car model is required';
    }
    if (model.length < 2) {
      return 'Enter a valid car model';
    }
    return null;
  }

  String? _validateLicensePlate(String? value) {
    final String plate = value?.trim() ?? '';
    if (plate.isEmpty) {
      return 'License plate is required';
    }
    if (plate.length < 5) {
      return 'Enter a valid license plate';
    }
    return null;
  }

  Future<void> _handleVehicleRegistration() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final String? uid = AuthService().getCurrentUserId();
    if (uid == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in before registering a vehicle'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final vehicle = VehicleModel(
      userId: uid,
      vehicleType: _selectedType,
      model: _carModelController.text.trim(),
      licensePlate: _licensePlateController.text.trim().toUpperCase(),
      color: _selectedColor,
      totalSeats: _seats,
    );

    try {
      await FirebaseFirestore.instance.collection('vehicles').add({
        ...vehicle.toMap(),
        'userId': uid,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle registered successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      debugPrint("Failed to save vehicle: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to register vehicle')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _incrementSeats() {
    if (_seats < 10) {
      setState(() {
        _seats++;
        _seatsController.text = _seats.toString();
      });
    }
  }

  void _decrementSeats() {
    if (_seats > 3) {
      setState(() {
        _seats--;
        _seatsController.text = _seats.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Vehicle')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "SELECT VEHICLE TYPE",
                  style: TextStyle(
                    color: AppColors.secondary, // Secondary Slate
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    VehicleTypeCard(
                      label: "Hatchback",
                      icon: Icons.directions_car_filled_outlined,
                      isSelected: _selectedType == "Hatchback",
                      onTap: () => setState(() => _selectedType = "Hatchback"),
                    ),

                    VehicleTypeCard(
                      label: "Sedan",
                      icon: Icons.airport_shuttle,
                      isSelected: _selectedType == "Sedan",
                      onTap: () => setState(() => _selectedType = "Sedan"),
                    ),

                    VehicleTypeCard(
                      label: "SUV",
                      icon: Icons.minor_crash,
                      isSelected: _selectedType == "SUV",
                      onTap: () => setState(() => _selectedType = "SUV"),
                    ),

                    VehicleTypeCard(
                      label: "Van",
                      icon: Icons.rv_hookup,
                      isSelected: _selectedType == "Van",
                      onTap: () => setState(() => _selectedType = "Van"),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                const Text(
                  "CAR MODEL",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary, // Slate secondary
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _carModelController,
                  textInputAction: TextInputAction.next,
                  validator: _validateCarModel,
                  decoration: InputDecoration(
                    hintText: "e.g. toyota corolla",
                    suffixIcon: const Icon(
                      Icons.edit,
                      color: AppColors.secondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                const Text(
                  "LICENSE PLATE",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary, // Slate secondary
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _licensePlateController,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.characters,
                  // Add this line to force character transformation actively while typing
                  inputFormatters: [UpperCaseTextFormatter()],
                  validator: _validateLicensePlate,
                  decoration: InputDecoration(
                    hintText: "e.g. ABC-1234",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  "VEHICLE COLOR",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary, // Slate secondary
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),

                VehicleColorPicker(
                  selectedColor: _selectedColor,
                  onColorSelected: (colorName) {
                    setState(() {
                      _selectedColor = colorName;
                    });
                  },
                ),
                const SizedBox(height: 15),
                const Text(
                  "SEATS AVAILABLE",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary, // Slate secondary
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _seatsController,
                  readOnly: true, // Prevents keyboard
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    // Buttons calling the separate functions
                    prefixIcon: IconButton(
                      icon: const Icon(Icons.remove),
                      color: AppColors.secondary,
                      onPressed: _decrementSeats,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.add),
                      color: AppColors.secondary,
                      onPressed: _incrementSeats,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: "REGISTER VEHICLE",
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _handleVehicleRegistration,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
