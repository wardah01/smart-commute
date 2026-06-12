import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ride_model.dart';

class RideService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createRide(RideModel ride) async {
    try {
      final docRef = _db.collection('rides').doc();
      await docRef.set({...ride.toMap(), 'rideId': docRef.id});
    } catch (e) {
      throw Exception("Firestore Error: $e");
    }
  }

  Future<List<RideModel>> searchAvailableRides({
    required String origin,
    required String destination,
  }) async {
    try {
      final Timestamp now = Timestamp.now();

  
      final String normalizedOrigin = origin.trim().toLowerCase();
      final String normalizedDestination = destination.trim().toLowerCase();

      final QuerySnapshot snapshot = await _db
          .collection('rides')
          .where(
            'leavingFrom',
            isEqualTo: normalizedOrigin,
          ) 
          .where(
            'goingTo',
            isEqualTo: normalizedDestination,
          ) 
          .where('departureTime', isGreaterThanOrEqualTo: now)
          .orderBy(
            'departureTime',
            descending: false,
          ) // ascending = nearest first
          .get();

    
      final List<RideModel> rides = snapshot.docs
          .map(
            (doc) =>
                RideModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      return rides;
    } catch (e) {
      throw Exception("Error searching rides: $e");
    }
  }

  
  Future<List<RideModel>> searchAvailableRidesWithLimit({
    required String origin,
    required String destination,
    int limit = 10,
  }) async {
    try {
      final Timestamp now = Timestamp.now();

      final String normalizedOrigin = origin.trim().toLowerCase();
      final String normalizedDestination = destination.trim().toLowerCase();

      final QuerySnapshot snapshot = await _db
          .collection('rides')
          .where(
            'leavingFrom',
            isEqualTo: normalizedOrigin,
          ) 
          .where(
            'goingTo',
            isEqualTo: normalizedDestination,
          ) 
          .where('departureTime', isGreaterThanOrEqualTo: now)
          .orderBy('departureTime', descending: false)
          .limit(limit)
          .get();

      return snapshot.docs
          .map(
            (doc) =>
                RideModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      throw Exception("Error searching rides: $e");
    }
  }
}
