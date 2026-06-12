import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/chat_room_model.dart';
import 'package:smart_commute/screens/conversation_screen.dart';
import 'package:smart_commute/services/chat_service.dart';

class ChatsScreen extends StatelessWidget {
  static const String id = 'chats_screen';
  const ChatsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ChatService chatService = ChatService();

    // 1. Try to read parameters passed from explicit route pushes
    final Object? argumentsObj = ModalRoute.of(context)?.settings.arguments;
    
    // 2. FIXED: If routing arguments are null (Bottom Nav Bar), automatically pull the authentic live session ID
    final String currentUserId = argumentsObj is String 
        ? argumentsObj 
        : (FirebaseAuth.instance.currentUser?.uid ?? ''); 

    // Guardrail against missing session variables
    if (currentUserId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text("User session missing. Please log in again."),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Chats")),
      body: StreamBuilder<QuerySnapshot>(
        stream: chatService.getChatsInboxStream(currentUserId),
        builder: (context, snapshot) {
          print("====================================");
          print("=== CHATS SCREEN DIAGNOSTICS ===");
          print("• Current Logged-In User ID: '$currentUserId'");
          print("• Stream Connection State  : ${snapshot.connectionState}");
          print("• Does Snapshot Have Data? : ${snapshot.hasData}");
          print("• Does Snapshot Have Error?: ${snapshot.hasError}");
          
          // DIAGNOSTIC FIX: Intercept errors here BEFORE checking for hasData or empty listings
          if (snapshot.hasError) {
            print("❌ Live Firebase Error Output: ${snapshot.error}");
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Firebase Error:\n${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            print("ℹ️ Stream connected successfully but returned exactly 0 records.");
            print("====================================");
            return const Center(child: Text("No conversations yet."));
          }

          print("✅ SUCCESS: Stream returned ${snapshot.data!.docs.length} chat document(s)!");
          print("====================================");

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final chatRoom = ChatRoomModel.fromDocument(doc);
              
              final isDriver = chatRoom.driverId == currentUserId;
              final displayName = isDriver ? chatRoom.passengerName : chatRoom.driverName;

              return ListTile(
                leading: CircleAvatar(
                  child: Text(displayName.isNotEmpty ? displayName[0].toUpperCase() : "?"),
                ),
                title: Text(displayName),
                subtitle: Text(
                  chatRoom.lastMessage, 
                  maxLines: 1, 
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    ConversationScreen.id,
                    arguments: {
                      'bookingId': chatRoom.bookingId,
                      'currentUserId': currentUserId,
                      'driverId': chatRoom.driverId,
                      'passengerId': chatRoom.passengerId,
                      'driverName': chatRoom.driverName,
                      'passengerName': chatRoom.passengerName,
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}