import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_commute/models/booking_model.dart';

class BookingAcceptanceException implements Exception {
  final String message;

  BookingAcceptanceException(this.message);

  @override
  String toString() => message;
}

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Create a brand new booking request (Passenger Side)
  Future<void> createBookingRequest(BookingModel booking) async {
    try {
      await _db.collection('bookings').add(booking.toMap());
    } catch (e) {
      throw Exception('Failed to submit booking request: $e');
    }
  }

  // 2. Accept a Booking Request safely using a Transaction (Driver Side)
  Future<void> acceptBookingRequest(String bookingId, String rideId, int seatsRequested) async {
    // Reference points to the specific documents in the cloud
    final DocumentReference bookingRef = _db.collection('bookings').doc(bookingId);
    final DocumentReference rideRef = _db.collection('rides').doc(rideId);

    try {
      await _db.runTransaction((transaction) async {
        final DocumentSnapshot bookingSnapshot = await transaction.get(bookingRef);
        final DocumentSnapshot rideSnapshot = await transaction.get(rideRef);

        if (!bookingSnapshot.exists) {
          throw BookingAcceptanceException('This booking request no longer exists.');
        }
        
        if (!rideSnapshot.exists) {
          throw BookingAcceptanceException('This ride listing no longer exists.');
        }

        final bookingData = bookingSnapshot.data() as Map<String, dynamic>;
        final currentStatus = (bookingData['status'] ?? '').toString().toLowerCase();
        if (currentStatus != 'pending') {
          throw BookingAcceptanceException('This request is no longer pending.');
        }

        // Step B: Extract the current remaining seats safely
        final int currentSeatsLeft = (rideSnapshot['seatsRemaining'] as num?)?.toInt() ?? 0;

        // Step C: Check if there are still enough seats available
        if (currentSeatsLeft < seatsRequested) {
          throw BookingAcceptanceException('Cannot accept request. Ride is already full.');
        }

        // Step D: Calculate new seat count
        final int updatedSeats = currentSeatsLeft - seatsRequested;

        // Step E: Execute atomic updates simultaneously
        transaction.update(bookingRef, {'status': 'confirmed'});
        transaction.update(rideRef, {'seatsRemaining': updatedSeats});
      });
    } catch (e) {
      if (e is BookingAcceptanceException) {
        rethrow;
      }

      throw Exception('Transaction failed: ${e.toString()}');
    }
  }

  // 3. Reject a Booking Request (Driver Side - No seats to calculate, simple update)
  Future<void> rejectBookingRequest(String bookingId) async {
    try {
      await _db.collection('bookings').doc(bookingId).update({
        'status': 'declined',
      });
    } catch (e) {
      throw Exception('Failed to reject booking request: $e');
    }
  }
}