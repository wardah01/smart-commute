import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationModel {
  final String id;
  final String receiverId;
  final String type; 
  final DateTime timestamp;
  final bool isRead;
  final String passengerName;
  final String driverName;
  final String origin;
  final String destination;
  final int seatsCount;

  NotificationModel({
    required this.id,
    required this.receiverId,
    required this.type,
    required this.timestamp,
    required this.isRead,
    required this.passengerName,
    required this.driverName,
    required this.origin,
    required this.destination,
    required this.seatsCount,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    debugPrint("=== MODEL PARSING START ===");
    debugPrint("Doc ID: ${doc.id}");
    debugPrint("Raw Type in DB: '${data['type']}'");
    debugPrint("Raw ReceiverId in DB: '${data['receiverId']}'");
    debugPrint("Raw Fields Map: $data");

    DateTime parsedTimestamp = DateTime.now();
    if (data['timestamp'] is Timestamp) {
      parsedTimestamp = (data['timestamp'] as Timestamp).toDate();
    }

    // Standardize types to avoid casing mismatches
    final String cleanType = (data['type'] ?? '').toString().toLowerCase().trim();
    debugPrint("Standardized Type Result: '$cleanType'");
    debugPrint("=== MODEL PARSING END ===");

    return NotificationModel(
      id: doc.id,
      receiverId: data['receiverId'] ?? '',
      type: cleanType,
      isRead: data['isRead'] ?? false,
      timestamp: parsedTimestamp,
      passengerName: data['passengerName'] ?? '',
      driverName: data['driverName'] ?? '',
      origin: data['origin'] ?? '',
      destination: data['destination'] ?? '',
      seatsCount: data['seatsCount'] ?? 1,
    );
  }
}