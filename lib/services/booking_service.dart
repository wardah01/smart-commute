import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_commute/models/booking_model.dart';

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
        // Step A: Get the latest, freshest snapshot of the ride directly from the server
        DocumentSnapshot rideSnapshot = await transaction.get(rideRef);
        
        if (!rideSnapshot.exists) {
          throw Exception("This ride listing no longer exists.");
        }

        // Step B: Extract the current remaining seats safely
        int currentSeatsLeft = rideSnapshot['seatsRemaining'] ?? 0;

        // Step C: Check if there are still enough seats available
        if (currentSeatsLeft < seatsRequested) {
          throw Exception("Cannot accept request. Not enough seats remaining!");
        }

        // Step D: Calculate new seat count
        int updatedSeats = currentSeatsLeft - seatsRequested;

        // Step E: Execute atomic updates simultaneously
        transaction.update(bookingRef, {'status': 'accepted'});
        transaction.update(rideRef, {'seatsRemaining': updatedSeats});
      });
    } catch (e) {
      throw Exception('Transaction failed: ${e.toString()}');
    }
  }

  // 3. Reject a Booking Request (Driver Side - No seats to calculate, simple update)
  Future<void> rejectBookingRequest(String bookingId) async {
    try {
      await _db.collection('bookings').doc(bookingId).update({
        'status': 'rejected',
      });
    } catch (e) {
      throw Exception('Failed to reject booking request: $e');
    }
  }
}