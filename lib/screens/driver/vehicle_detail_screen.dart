import 'package:flutter/material.dart';

class VehicleDetailScreen extends StatefulWidget {
 
// 1. Declare the variable that will "catch" the data
  final Map<String, dynamic> userData;

  // 2. Add it to the constructor (the "hands" that catch the suitcase)
  const VehicleDetailScreen({
    super.key, 
    required this.userData, // Add this line
  });
  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('Enter your vehicle details')),
    );
  }
}