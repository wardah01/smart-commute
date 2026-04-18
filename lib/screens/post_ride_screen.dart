import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/models/vehicle_model.dart';
import 'package:smart_commute/screens/register_vehicle_screen.dart';
import 'package:smart_commute/services/auth_service.dart';
import 'package:smart_commute/services/ride_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/validators.dart';
import 'package:smart_commute/widgets/custom_button.dart';
import 'package:smart_commute/widgets/post_ride_no_vehicle_banner.dart';
import 'package:smart_commute/widgets/post_ride_vehicle_selector.dart';
import 'package:smart_commute/widgets/vehicle_switcher_bottom_sheet.dart';

class PostRideScreen extends StatefulWidget {
  static const String id = 'post_ride_screen';
  const PostRideScreen({super.key});

  @override
  State<PostRideScreen> createState() => _PostRideScreenState();
}

class _PostRideScreenState extends State<PostRideScreen> {
  final _formKey = GlobalKey<FormState>();
  int _seats = 1;
  bool _isLoading = false;
  String? _selectedVehicleId;
  final TextEditingController _leavingFromController = TextEditingController();
  final TextEditingController _stopoversController = TextEditingController();
  final TextEditingController _goingToController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _seatsController = TextEditingController(
    text: "1",
  );
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _leavingFromController.dispose();
    _stopoversController.dispose();
    _goingToController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  RideModel _buildRideModel({required String driverId}) {
    final stopovers = _stopoversController.text
        .split('\n')
        .map((stop) => stop.trim())
        .where((stop) => stop.isNotEmpty)
        .toList();

    return RideModel(
      driverId: driverId,
      leavingFrom: _leavingFromController.text.trim(),
      stopovers: stopovers,
      goingTo: _goingToController.text.trim(),
      date: _dateController.text.trim(),
      time: _timeController.text.trim(),
      pricePerPassenger: double.tryParse(_priceController.text.trim()) ?? 0,
      seatsAvailable: _seats,
      notes: _notesController.text.trim(),
    );
  }

  void _onPublishRide() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final driverId = AuthService().getCurrentUserId();
      if (driverId == null || driverId.isEmpty) {
        throw Exception("You must be logged in to publish a ride.");
      }

      final ride = _buildRideModel(driverId: driverId);
      await RideService().createRide(ride);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Journey Published Successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Date Picker Logic
  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), // Prevents picking past dates
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  // Time Picker Logic
  Future<void> _selectTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _timeController.text = picked.format(context);
      });
    }
  }

  void _incrementSeats() {
    if (_seats < 10) {
      // Practical limit for a car
      setState(() {
        _seats++;
        _seatsController.text = _seats.toString();
      });
    }
  }

  void _decrementSeats() {
    if (_seats > 1) {
      // Prevents 0 or negative seats
      setState(() {
        _seats--;
        _seatsController.text = _seats.toString();
      });
    }
  }

  Stream<List<VehicleModel>> _registeredVehiclesStream() {
    final String? uid = AuthService().getCurrentUserId();
    if (uid == null || uid.isEmpty) {
      return Stream<List<VehicleModel>>.value([]);
    }

    return FirebaseFirestore.instance
        .collection('vehicles')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VehicleModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  VehicleModel _resolveSelectedVehicle(List<VehicleModel> vehicles) {
    if (_selectedVehicleId == null) {
      return vehicles.first;
    }

    for (final vehicle in vehicles) {
      if (vehicle.id == _selectedVehicleId) {
        return vehicle;
      }
    }

    return vehicles.first;
  }

  Future<void> _openVehicleSwitcherBottomSheet(List<VehicleModel> vehicles) async {
    final VehicleModel currentlySelected = _resolveSelectedVehicle(vehicles);
    final String initialVehicleId =
        currentlySelected.id ?? vehicles.first.id ?? 'vehicle_0';

    final String? selectedVehicleId = await showVehicleSwitcherBottomSheet(
      context: context,
      vehicles: vehicles,
      initialVehicleId: initialVehicleId,
    );

    if (!mounted || selectedVehicleId == null) {
      return;
    }

    setState(() {
      _selectedVehicleId = selectedVehicleId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Post a Ride",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                StreamBuilder<List<VehicleModel>>(
                  stream: _registeredVehiclesStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return PostRideNoVehicleBanner(
                        onTap: () {
                          Navigator.pushNamed(context, RegisterVehicleScreen.id);
                        },
                      );
                    }

                    final vehicles = snapshot.data ?? [];
                    if (vehicles.isEmpty) {
                      return PostRideNoVehicleBanner(
                        onTap: () {
                          Navigator.pushNamed(context, RegisterVehicleScreen.id);
                        },
                      );
                    }

                    final selectedVehicle = _resolveSelectedVehicle(vehicles);
                    return PostRideVehicleSelector(
                      vehicles: vehicles,
                      selectedVehicle: selectedVehicle,
                      onAddCar: () {
                        Navigator.pushNamed(context, RegisterVehicleScreen.id);
                      },
                      onSwitchCars: () {
                        _openVehicleSwitcherBottomSheet(vehicles);
                      },
                    );
                  },
                ),

                SizedBox(height: 15),

                Text(
                  "LEAVING FROM",
                  style: TextStyle(
                    color: AppColors.secondary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _leavingFromController,
                  decoration: const InputDecoration(
                    hintText: 'City, street, or station',
                    prefixIcon: Icon(
                      Icons.my_location,
                      color: AppColors.secondary,
                    ),
                  ),
                  validator: Validators.validateLocation,
                ),

                const SizedBox(height: 15),

                Text(
                  "STOPOVERS (OPTIONAL)",
                  style: TextStyle(
                    color: AppColors.secondary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _stopoversController,
                  maxLines: 4, // Allows for a few lines of stops
                  keyboardType: TextInputType.multiline,

                  decoration: const InputDecoration(
                    hintText: "Add stopover destinations, one per line...",

                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),

                SizedBox(height: 15),

                Text(
                  "GOING TO",
                  style: TextStyle(
                    color: AppColors.secondary, // Secondary Slate
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _goingToController,
                  decoration: const InputDecoration(
                    hintText: 'Enter your destination',
                    prefixIcon: Icon(
                      Icons.location_on,
                      color: AppColors.secondary,
                    ),
                  ),
                  validator: Validators.validateLocation,
                ),
                SizedBox(height: 15),
                Row(
                  children: [
                    // --- DATE FIELD ---
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "DATE",
                            style: TextStyle(
                              color: AppColors.secondary, // Secondary Slate
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _dateController,
                            readOnly: true, // User must use the picker
                            onTap: () => _selectDate(context),
                            decoration: InputDecoration(
                              hintText: "Select Date",
                              prefixIcon: const Icon(
                                Icons.calendar_today,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: Validators.validateDate,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),

                    // --- TIME FIELD ---
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TIME",
                            style: TextStyle(
                              color: AppColors.secondary, // Secondary Slate
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _timeController,
                            readOnly: true,
                            onTap: () => _selectTime(context),
                            decoration: InputDecoration(
                              hintText: "Select Time",
                              prefixIcon: const Icon(
                                Icons.access_time,
                                size: 18,
                                color: AppColors.secondary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: Validators.validateTime,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                const Text(
                  "PRICE PER PASSENGER",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary, // Slate secondary
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: "Enter price (e.g., 5.00)",
                    prefixIcon: const Icon(
                      Icons.attach_money,
                      color: AppColors.secondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: Validators.validatePrice,
                ),
                SizedBox(height: 15),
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
                SizedBox(height: 15),
                const Text(
                  "DRIVER'S NOTES (OPTIONAL)",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary, // Slate secondary
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  maxLength: 150,

                  decoration: InputDecoration(
                    hintText: "e.g., Please be on time",
                  ),
                ),
                const SizedBox(height: 32),

                CustomButton(
                  text: "PUBLISH RIDE",
                  isLoading: _isLoading,
                  onPressed: _onPublishRide,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
