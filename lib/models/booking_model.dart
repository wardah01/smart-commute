import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookingId;     
  final String rideId;         // Link to the 'rides' collection
  final String leavingFrom;   // Origin of the ride at booking time
  final String goingTo;       // Destination of the ride at booking time
  final String passengerId;    // The UID of the person booking
  final String driverId;       // The UID of the driver offering the ride
  final String status;         // 'pending', 'accepted', 'rejected', or 'completed'
  final int seatsBooked;       // Number of seats the passenger chose
  final double totalPrice;     // The summed up fare (Price per seat * Seats)
  final DateTime? bookedAt;     // Nullable because Firestore assigns it on the server side

  BookingModel({
    required this.bookingId,
    required this.rideId,
    required this.leavingFrom,
    required this.goingTo,
    required this.passengerId,
    required this.driverId,
    required this.status,
    required this.seatsBooked,
    required this.totalPrice,
    this.bookedAt,
  });

  // Convert Firebase Document to BookingModel object
  factory BookingModel.fromMap(Map<String, dynamic> data, String documentId) {
    return BookingModel(
      bookingId: documentId,
      rideId: data['rideId'] ?? '',
      leavingFrom: data['leavingFrom'] ?? '',
      goingTo: data['goingTo'] ?? '',
      passengerId: data['passengerId'] ?? '',
      driverId: data['driverId'] ?? '',
      status: data['status'] ?? 'pending', // CHANGED: Defaults to pending request
      seatsBooked: data['seatsBooked'] ?? 1,
      totalPrice: (data['totalPrice'] ?? 0.0).toDouble(),
      bookedAt: data['bookedAt'] != null 
          ? (data['bookedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Convert BookingModel object back to a Map for saving to Firebase
  Map<String, dynamic> toMap() {
    return {
      'rideId': rideId,
      'leavingFrom': leavingFrom,
      'goingTo': goingTo,
      'passengerId': passengerId,
      'driverId': driverId,
      'status': status, // Will be passed as 'pending' initially
      'seatsBooked': seatsBooked,
      'totalPrice': totalPrice,
      'bookedAt': FieldValue.serverTimestamp(), // Overwrites with exact server time
    };
  }
}