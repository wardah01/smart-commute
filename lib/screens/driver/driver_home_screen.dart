import 'package:flutter/material.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  int _currentIndex=0;
  final List<Widget> _screens = [
    const Center(child: Text("Search Rides (Module 4)")), // Replace with SearchScreen()
    const Center(child: Text("My Bookings (Module 4)")), // Replace with BookingsScreen()
    const Center(child: Text("Offer a Ride (Module 3)")), // Replace with OfferRideScreen()
    const Center(child: Text("Profile (Module 2)")),     // Replace with ProfileScreen()
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    body: _screens[_currentIndex],
    bottomNavigationBar: BottomNavigationBar(
      currentIndex: _currentIndex,
     onTap: (index){
      setState(() {
        _currentIndex = index;
      });
     }, 
      
      
      
      
      items: [
      BottomNavigationBarItem(icon: Icon(Icons.access_alarm_sharp),label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.access_alarm_sharp),label:'My rides'),
      BottomNavigationBarItem(icon: Icon(Icons.access_alarm_sharp),label:'Post rides')
    ]),
    );
  }
}