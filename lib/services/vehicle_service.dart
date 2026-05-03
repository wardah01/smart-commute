import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/models/vehicle_model.dart';

class VehicleService {
  static final _vehicles = FirebaseFirestore.instance.collection('vehicles');

  /// Fetch vehicle for a given ride. Tries `vehicleId` first, then falls back
  /// to querying by the ride's `driverId`.
  static Future<VehicleModel?> fetchVehicleForRide(RideModel ride) async {
    try {
      if (ride.vehicleId.isNotEmpty) {
        final doc = await _vehicles.doc(ride.vehicleId).get();
        final data = doc.data();
        if (doc.exists && data != null) {
          return VehicleModel.fromMap(data, doc.id);
        }
      }

      final query = await _vehicles.where('userId', isEqualTo: ride.driverId).limit(1).get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return VehicleModel.fromMap(doc.data(), doc.id);
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  static Future<VehicleModel?> fetchVehicleById(String id) async {
    try {
      final doc = await _vehicles.doc(id).get();
      final data = doc.data();
      if (doc.exists && data != null) return VehicleModel.fromMap(data, doc.id);
    } catch (_) {}
    return null;
  }

  static Future<VehicleModel?> fetchVehicleByUserId(String userId) async {
    try {
      final query = await _vehicles.where('userId', isEqualTo: userId).limit(1).get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return VehicleModel.fromMap(doc.data(), doc.id);
      }
    } catch (_) {}
    return null;
  }
}

