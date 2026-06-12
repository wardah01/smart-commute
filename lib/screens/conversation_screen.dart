import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/chat_room_model.dart'; // Ensure this targets your combined ChatRoom & MessageModel location
import 'package:smart_commute/models/message_model.dart';
import 'package:smart_commute/services/chat_service.dart'; // Imported your new service layer

class ConversationScreen extends StatefulWidget {
  static const String id = 'conversation_screen';
  const ConversationScreen({Key? key}) : super(key: key);

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  // 1. Initialize your custom ChatService instance
  final ChatService _chatService = ChatService();

  @override
  Widget build(BuildContext context) {
    // Safely extract arguments map with fallback defaults to prevent Null runtime type errors
    final Object? argsObj = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> args = argsObj is Map<String, dynamic> ? argsObj : {};
    
    final String bookingId = (args['bookingId'] ?? '').toString();
    final String currentUserId = (args['currentUserId'] ?? '').toString();
    final String driverId = (args['driverId'] ?? '').toString();
    final String passengerId = (args['passengerId'] ?? '').toString();
    final String driverName = (args['driverName'] ?? 'Driver').toString();
    final String passengerName = (args['passengerName'] ?? 'Passenger').toString();

    // Defensive validation step
    if (bookingId.isEmpty || currentUserId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("Error loading conversation parameters.")),
      );
    }

    final isDriver = driverId == currentUserId;
    final chatPartnerName = isDriver ? passengerName : driverName;

    void _sendMessage() async {
      final text = _messageController.text.trim();
      if (text.isEmpty) return;
      _messageController.clear();

      // 2. Divert database write orchestration straight to your isolated Service component
      await _chatService.sendChatMessage(
        bookingId: bookingId,
        senderId: currentUserId,
        driverId: driverId,
        passengerId: passengerId,
        driverName: driverName,
        passengerName: passengerName,
        text: text,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(chatPartnerName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // 3. Updated stream declaration to use the clean service method path
              stream: _chatService.getMessagesStream(bookingId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final message = MessageModel.fromDocument(docs[index]);
                    final isMe = message.senderId == currentUserId;

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.teal[100] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(message.text),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: "Discuss price, stopovers...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send), onPressed: _sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}