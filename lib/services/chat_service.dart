import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_commute/models/message_model.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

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

  Stream<QuerySnapshot> getMessagesStream(String driverId, String passengerId) {
    final String permanentChatId = getChatRoomId(driverId, passengerId);
    return _db
        .collection('chats')
        .doc(permanentChatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  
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

    final String permanentChatId = getChatRoomId(driverId, passengerId);
    final chatRef = _db.collection('chats').doc(permanentChatId);
    final batch = _db.batch();

    batch.set(chatRef, {
      'bookingId':
          bookingId,
      'driverId': driverId,
      'passengerId': passengerId,
      'participantIds': [driverId, passengerId],
      'driverName': driverName,
      'passengerName': passengerName,
      'lastMessage': text.trim(),
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

  
    final msgRef = chatRef.collection('messages').doc();
    batch.set(msgRef, {
      'senderId': senderId,
      'text': text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> deleteMessage({
    required String driverId,
    required String passengerId,
    required MessageModel message,
  }) async {
    try {
      final String currentUserId = _auth.currentUser?.uid ?? '';

      if (currentUserId != message.senderId) {
        print("🚫 Unauthorized! You can only delete your own messages.");
        return;
      }

      final String permanentChatId = getChatRoomId(driverId, passengerId);

      await _db
          .collection('chats')
          .doc(permanentChatId)
          .collection('messages')
          .doc(message.messageId)
          .delete();

      print("🗑️ Message successfully deleted.");
    } catch (e) {
      print("❌ Error deleting message: $e");
    }
  }

  Future<void> deleteChatRoom({
    required String driverId,
    required String passengerId,
  }) async {
    try {
      final String permanentChatId = getChatRoomId(driverId, passengerId);

      var messagesCollection = _db
          .collection('chats')
          .doc(permanentChatId)
          .collection('messages');

      var messagesSnapshot = await messagesCollection.get();

      WriteBatch batch = _db.batch();
      for (var doc in messagesSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      await _db.collection('chats').doc(permanentChatId).delete();
      print("🗑️ Master chatroom wiped cleanly under Choice A requirements.");
    } catch (e) {
      print("❌ Critical tracking failure while purging room files: $e");
    }
  }
}
