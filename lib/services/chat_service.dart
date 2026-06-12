import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// HELPER FUNCTION: Generates a unique, permanent document name for two users
  /// by sorting their UIDs alphabetically. This guarantees UserA_UserB and 
  /// UserB_UserA always target the exact same room file path.
  String getChatRoomId(String uidA, String uidB) {
    return uidA.compareTo(uidB) < 0 ? '${uidA}_$uidB' : '${uidB}_$uidA';
  }

  // 1. Streams the Inbox Conversations for a specific user account (UNTOUCHED)
  Stream<QuerySnapshot> getChatsInboxStream(String currentUserId) {
    return _db
        .collection('chats')
        .where('participantIds', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // 2. UPDATED: Streams message bubbles inside a permanent conversation room based on participant UIDs
  Stream<QuerySnapshot> getMessagesStream(String driverId, String passengerId) {
    final String permanentChatId = getChatRoomId(driverId, passengerId);
    return _db
        .collection('chats')
        .doc(permanentChatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // 3. UPDATED: Atomically handles delivery using a permanent combined user ID
  Future<void> sendChatMessage({
    required String bookingId,
    required String senderId,
    required String driverId,
    required String passengerId,
    required String driverName,
    required String passengerName,
    required String text,
  }) async {
    if (text.trim().isEmpty) return;

    // CHANGED: Instead of bookingId, force the path to be the unified user-pair string hash
    final String permanentChatId = getChatRoomId(driverId, passengerId);
    final chatRef = _db.collection('chats').doc(permanentChatId); 
    final batch = _db.batch();

    // Re-initialize parent metadata keys safely
    batch.set(chatRef, {
      'bookingId': bookingId, // CHANGED: Move the bookingId context here to track the active trip!
      'driverId': driverId,
      'passengerId': passengerId,
      'participantIds': [driverId, passengerId],
      'driverName': driverName,
      'passengerName': passengerName,
      'lastMessage': text.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Append new text entry document into the inner subcollection array path
    final msgRef = chatRef.collection('messages').doc(); 
    batch.set(msgRef, {
      'senderId': senderId,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}