import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ride_model.dart';


class RideService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Creates a new ride document in Firestore with a properly converted departureTime
  ///
  /// Usage Example:
  /// ```dart
  /// DateTime departure = combineDateAndTime('26/4/2026', '1:11 PM');
  /// RideModel newRide = RideModel(
  ///   driverId: userId,
  ///   leavingFrom: 'Karachi',
  ///   goingTo: 'Lahore',
  ///   date: '26/4/2026',
  ///   time: '1:11 PM',
  ///   departureTime: Timestamp.fromDate(departure),
  ///   // ... other fields
  /// );
  /// await rideService.createRide(newRide);
  /// ```
  Future<void> createRide(RideModel ride) async {
    try {
      final docRef = _db.collection('rides').doc();
      await docRef.set({
        ...ride.toMap(),
        'rideId': docRef.id,
      });
    } catch (e) {
      throw Exception("Firestore Error: $e");
    }
  }

  /// Searches for available rides from origin to destination
  ///
  /// This function:
  /// 1. Queries the 'rides' collection for matching origin and destination
  /// 2. Filters out past rides by comparing departureTime with current time
  /// 3. Orders results by departureTime (nearest first)
  ///
  /// Why this works:
  /// - Timestamps can be directly compared with DateTime.now()
  /// - Ordering by Timestamp is efficient and returns results sorted
  /// - This prevents showing rides that have already departed
  ///
  /// Parameters:
  ///   - origin: The starting location (e.g., 'Karachi')
  ///   - destination: The ending location (e.g., 'Lahore')
  ///
  /// Returns:
  ///   - A list of RideModel objects sorted by departure time
  ///
  /// Example:
  /// ```dart
  /// List<RideModel> rides = await rideService.searchAvailableRides(
  ///   origin: 'Karachi',
  ///   destination: 'Lahore',
  /// );
  /// rides.forEach((ride) => print('${ride.leavingFrom} -> ${ride.goingTo}'));
  /// ```
  Future<List<RideModel>> searchAvailableRides({
    required String origin,
    required String destination,
  }) async {
    try {
      // Get the current time as a Timestamp for comparison
      final Timestamp now = Timestamp.now();

      // Query the database with three conditions:
      // 1. leavingFrom matches origin
      // 2. goingTo matches destination
      // 3. departureTime >= now (only future rides)
      final QuerySnapshot snapshot = await _db
          .collection('rides')
          .where('leavingFrom', isEqualTo: origin)
          .where('goingTo', isEqualTo: destination)
          .where('departureTime', isGreaterThanOrEqualTo: now)
          .orderBy(
            'departureTime',
            descending: false,
          ) // ascending = nearest first
          .get();

      // Convert each document to a RideModel object
      final List<RideModel> rides = snapshot.docs
          .map((doc) => RideModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      return rides;
    } catch (e) {
      throw Exception("Error searching rides: $e");
    }
  }

  /// Alternative: Search with pagination support for large result sets
  ///
  /// This is useful if you have many rides to display at once
  /// to avoid loading everything in memory
  Future<List<RideModel>> searchAvailableRidesWithLimit({
    required String origin,
    required String destination,
    int limit = 10,
  }) async {
    try {
      final Timestamp now = Timestamp.now();

      final QuerySnapshot snapshot = await _db
          .collection('rides')
          .where('leavingFrom', isEqualTo: origin)
          .where('goingTo', isEqualTo: destination)
          .where('departureTime', isGreaterThanOrEqualTo: now)
          .orderBy('departureTime', descending: false)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => RideModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception("Error searching rides: $e");
    }
  }
}
