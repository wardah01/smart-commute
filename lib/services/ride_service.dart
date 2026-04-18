import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ride_model.dart';

class RideService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  
  Future<void> createRide(RideModel ride) async {
    try {
    
      await _db.collection('rides').add(ride.toMap());
    } catch (e) {
    
      throw Exception("Firestore Error: $e");
    }
  }
}