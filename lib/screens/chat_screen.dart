import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/chat_room_model.dart';
import 'package:smart_commute/screens/conversation_screen.dart';
import 'package:smart_commute/services/chat_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/timeformatter.dart';
import 'package:smart_commute/widgets/app_drawer.dart';
import 'package:smart_commute/widgets/notification_badge_icon.dart';

class ChatsScreen extends StatelessWidget {
  
  static const String id = 'chats_screen';
  const ChatsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ChatService chatService = ChatService();

    final Object? argumentsObj = ModalRoute.of(context)?.settings.arguments;

    final String currentUserId = argumentsObj is String
        ? argumentsObj
        : (FirebaseAuth.instance.currentUser?.uid ?? '');

    if (currentUserId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("User session missing. Please log in again.")),
      );
    }

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Chats",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
        
        
        const NotificationBadgeIcon(iconColor: Colors.white),
        const SizedBox(width: 10), // Clean spacing padding
      
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: chatService.getChatsInboxStream(currentUserId),
        builder: (context, snapshot) {
          print("====================================");
          print("=== CHATS SCREEN DIAGNOSTICS ===");
          print("• Current Logged-In User ID: '$currentUserId'");
          print("• Stream Connection State  : ${snapshot.connectionState}");
          print("• Does Snapshot Have Data? : ${snapshot.hasData}");
          print("• Does Snapshot Have Error?: ${snapshot.hasError}");

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Firebase Error:\n${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No conversations yet."));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
           itemBuilder: (context, index) {
  final doc = snapshot.data!.docs[index];
  final chatRoom = ChatRoomModel.fromDocument(doc);

  final isDriver = chatRoom.driverId == currentUserId;
  final displayName = isDriver
      ? chatRoom.passengerName
      : chatRoom.driverName;

  // Wrap everything inside a Dismissible wrapper
  return Dismissible(
    key: Key(chatRoom.bookingId), // Uses the unique booking ID as the key
    direction: DismissDirection.endToStart, // Forces swipe from right to left
    
    // The modern reveal action background panel
    background: Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24.0),
      decoration: BoxDecoration(
        color: Colors.red.shade900.withOpacity(0.9), // Deep premium red match
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Delete",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
          ),
          SizedBox(width: 8),
          Icon(
            Icons.delete_sweep_rounded, // Distinct multi-document style purge icon
            color: Colors.white,
            size: 24,
          ),
        ],
      ),
    ),

    // Confirm callback pops a safety checkpoint box before full destruction
    confirmDismiss: (direction) async {
      return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Delete Chatroom?", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Text(
            "This will permanently erase your conversation log history with $displayName.",
            style: TextStyle(color: AppColors.textDarkMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false), // Dismisses dialog without executing
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true), // Confirms swipe deletion execution
              child: const Text("Delete", style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      );
    },

    // Runs once the confirmation dialog returns true
    onDismissed: (direction) {
      // Calls your database utility file
      chatService.deleteChatRoom(
        driverId: chatRoom.driverId,
        passengerId: chatRoom.passengerId,
        //bookingId: chatRoom.bookingId,
      );
    },

    // Your entire existing beautifully stylized layout moves here as the child container
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 16,
          ),
          leading: CircleAvatar(
            radius: 24,
            child: Text(
              displayName.isNotEmpty ? displayName[0].toUpperCase() : "?",
            ),
          ),
          title: Text(
            displayName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              chatRoom.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textDarkMuted, fontSize: 14),
            ),
          ),
          trailing: Text(
            TimeFormatter.formatTimestamp(chatRoom.lastMessageTime),
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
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
        ),
      ),
    ),
  );
},
          );
        },
      ),
    );
  }
}
