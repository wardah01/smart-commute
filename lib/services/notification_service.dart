import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationService {
  // Direct reference to your notifications collection group
  static final CollectionReference _notificationCollection =
      FirebaseFirestore.instance.collection('notifications');

  /// Creates a global notification document in Firestore programmatically.
  /// 
  /// [receiverId] - The UID of the user who should receive this alert.
  /// [title] - The bold heading on the layout card.
  /// [body] - The description text layout.
  /// [type] - Options: 'booking_accepted', 'seat_request', or 'trip_started'.
  static Future<void> sendNotification({
    required String receiverId,
    required String title,
    required String body,
    required String type,
  }) async {
    // Safety check to ensure we aren't writing with an invalid target routing key
    if (receiverId.isEmpty) {
      debugPrint("NOTIFICATION SERVICE WARNING: Target receiverId is empty. Aborting write.");
      return;
    }

    try {
      debugPrint("NOTIFICATION SERVICE: Attempting to write doc for: $receiverId");
      
      await _notificationCollection.add({
        'receiverId': receiverId,
        'title': title,
        'body': body,
        'type': type,
        'isRead': false, // Every notification starts as an unread alert
        'timestamp': FieldValue.serverTimestamp(), // Locked to server clock for data integrity
      });
      
      debugPrint("NOTIFICATION SERVICE SUCCESS: Document cleanly added to Firestore!");
    } catch (e, stackTrace) {
      debugPrint("NOTIFICATION SERVICE CRITICAL ERROR: $e");
      debugPrint("STACKTRACE: $stackTrace");
    }
  }
}