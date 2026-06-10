import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final CollectionReference _notifications =
      FirebaseFirestore.instance.collection('notifications');

  /// Programmatically creates a contextual notification document in Firestore.
  static Future<void> sendNotification({
    required String receiverId,
    required String type, // 'seat_requested', 'booking_accepted', etc.
    String passengerName = '',
    String driverName = '',
    String origin = '',
    String destination = '',
    int seatsCount = 1,
  }) async {
    if (receiverId.isEmpty) return;

    try {
      await _notifications.add({
        'receiverId': receiverId,
        'type': type,
        'isRead': false,
        'timestamp': FieldValue.serverTimestamp(),
        'passengerName': passengerName,
        'driverName': driverName,
        'origin': origin,
        'destination': destination,
        'seatsCount': seatsCount,
      });
    } catch (e) {
      debugPrint("FIRESTORE CRITICAL ERROR WRITING NOTIFICATION: $e");
    }
  }
}