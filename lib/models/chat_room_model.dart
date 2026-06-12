import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String bookingId;
  final String driverId;
  final String passengerId;
  final List<String> participantIds;
  final String driverName;
  final String passengerName;
  final String lastMessage;
  final Timestamp lastMessageTime;

  ChatRoomModel({
    required this.bookingId,
    required this.driverId,
    required this.passengerId,
    required this.participantIds,
    required this.driverName,
    required this.passengerName,
    required this.lastMessage,
    required this.lastMessageTime,
  });

  factory ChatRoomModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // 1. Safely cast the participantIds dynamic list to a clean String List
    final List<dynamic> rawParticipants = data['participantIds'] as List<dynamic>? ?? [];
    final List<String> parsedParticipants = rawParticipants.map((id) => id.toString()).toList();

    // 2. Safely capture the timestamp with a fallback for local latency during server writes
    final Timestamp parsedTime = data['lastMessageTime'] is Timestamp 
        ? data['lastMessageTime'] as Timestamp 
        : Timestamp.now(); // Fallback to current device time if Firestore hasn't returned server time yet

    return ChatRoomModel(
      // FIXED: Read bookingId out of the metadata map object payload, NOT the root document string path!
      bookingId: (data['bookingId'] ?? '').toString(), 
      driverId: (data['driverId'] ?? '').toString(),
      passengerId: (data['passengerId'] ?? '').toString(),
      participantIds: parsedParticipants,
      driverName: (data['driverName'] ?? '').toString(),
      passengerName: (data['passengerName'] ?? '').toString(),
      lastMessage: (data['lastMessage'] ?? '').toString(),
      lastMessageTime: parsedTime,
    );
  }
}