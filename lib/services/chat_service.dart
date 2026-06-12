import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. Streams the Inbox Conversations for a specific user account
  Stream<QuerySnapshot> getChatsInboxStream(String currentUserId) {
    return _db
        .collection('chats')
        .where('participantIds', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // 2. Streams real-time message bubbles inside a specific conversation room
  Stream<QuerySnapshot> getMessagesStream(String bookingId) {
    return _db
        .collection('chats')
        .doc(bookingId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // 3. Atomically handles the message delivery and parent metadata creation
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

    // FIXED: Explicitly force the document name to be the unique bookingId string!
    final chatRef = _db.collection('chats').doc(bookingId); 
    final batch = _db.batch();

    // Re-initialize parent metadata keys safely
    batch.set(chatRef, {
      'driverId': driverId,
      'passengerId': passengerId,
      'participantIds': [driverId, passengerId],
      'driverName': driverName,
      'passengerName': passengerName,
      'lastMessage': text.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Append new text entry document into the inner subcollection array path
    final msgRef = chatRef.collection('messages').doc(); // This inner one stays auto-generated
    batch.set(msgRef, {
      'senderId': senderId,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}