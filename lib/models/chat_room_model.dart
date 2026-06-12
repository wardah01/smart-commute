import 'package:cloud_firestore/cloud_firestore.dart';

// 1. SAFE CHAT ROOM MODEL (For the Chats Screen Inbox)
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
    // 1. Safely cast data to map, fallback to empty map if null
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // 2. Safe parsing for the participantIds dynamic array
    List<String> parsedParticipants = [];
    if (data['participantIds'] is List) {
      parsedParticipants = (data['participantIds'] as List)
          .map((item) => item.toString())
          .toList();
    }

    // 3. Safe extraction for the lastMessageTime Timestamp
    Timestamp parsedTime = Timestamp.now();
    if (data['lastMessageTime'] is Timestamp) {
      parsedTime = data['lastMessageTime'] as Timestamp;
    }

    return ChatRoomModel(
      bookingId: doc.id,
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