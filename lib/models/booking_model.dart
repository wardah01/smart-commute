import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookingId;     
  final String rideId;         // Link to the 'rides' collection
  final String passengerId;    // The UID of the person booking
  final String driverId;       // The UID of the driver offering the ride
  final String status;         // 'confirmed', 'canceled', or 'completed'
  final int seatsBooked;       // Number of seats the passenger chose
  final double totalPrice;     // The summed up fare (Price per seat * Seats)
  final DateTime bookedAt;     // When the transaction happened

  BookingModel({
    required this.bookingId,
    required this.rideId,
    required this.passengerId,
    required this.driverId,
    required this.status,
    required this.seatsBooked,
    required this.totalPrice,
    required this.bookedAt,
  });

  // Convert Firebase Document to BookingModel object
  factory BookingModel.fromMap(Map<String, dynamic> data, String documentId) {
    return BookingModel(
      bookingId: documentId,
      rideId: data['rideId'] ?? '',
      passengerId: data['passengerId'] ?? '',
      driverId: data['driverId'] ?? '',
      status: data['status'] ?? 'confirmed',
      seatsBooked: data['seatsBooked'] ?? 1,
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      bookedAt: (data['bookedAt'] as Timestamp).toDate(),
    );
  }

  // Convert BookingModel object back to a Map for saving to Firebase
  Map<String, dynamic> toMap() {
    return {
      'rideId': rideId,
      'passengerId': passengerId,
      'driverId': driverId,
      'status': status,
      'seatsBooked': seatsBooked,
      'totalPrice': totalPrice,
      'bookedAt': FieldValue.serverTimestamp(), // Always use server time for accuracy
    };
  }
}