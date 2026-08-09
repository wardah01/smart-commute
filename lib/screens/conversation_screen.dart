import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/message_model.dart';
import 'package:smart_commute/services/chat_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/timeformatter.dart'; 

class ConversationScreen extends StatefulWidget {
  static const String id = 'conversation_screen';
  const ConversationScreen({Key? key}) : super(key: key);

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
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

    // Defensive validation step - Updated to verify participant IDs exist
    if (currentUserId.isEmpty || driverId.isEmpty || passengerId.isEmpty) {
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

      // Divert database write orchestration straight to your isolated Service component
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
      appBar: AppBar(title: Text(chatPartnerName),
      centerTitle: false
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _chatService.getMessagesStream(driverId, passengerId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  itemCount: docs.length,
                itemBuilder: (context, index) {
  final message = MessageModel.fromDocument(docs[index]);
  final isMe = message.senderId == currentUserId;

  final String formattedTime = message.timestamp is Timestamp 
      ? TimeFormatter.formatTimestamp(message.timestamp as Timestamp)
      : '';

  // Wrap the entire Align widget inside a GestureDetector
  return GestureDetector(


    
    onLongPressStart: (LongPressStartDetails details) {
      // Guardrail: Only the sender can delete their own messages
      if (!isMe) return;

      // Capture screen position vectors
      final double left = details.globalPosition.dx;
      final double top = details.globalPosition.dy;

      // Drop down a context menu right under the thumb position
      showMenu(
        context: context,
        position: RelativeRect.fromLTRB(left, top, left + 1, top + 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      
        elevation: 8,
        items: [
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, color: Colors.red.shade400, size: 20),
                const SizedBox(width: 12),
                const Text(
                  'Unsend Message',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ).then((selectedValue) {
        if (selectedValue == 'delete') {
  
          _chatService.deleteMessage(
            driverId: driverId,
            passengerId: passengerId,
            message: message,
            );
        }
      });
    },
    child: Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // 1. THE CHAT BUBBLE CONTEXT BOX
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: isMe ? AppColors.primary : AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(16).copyWith(
                bottomLeft: Radius.circular(isMe ? 16 : 4),  // Chat tail effect
                bottomRight: Radius.circular(isMe ? 4 : 16), // Chat tail effect
              ),
            ),
            child: Text(
              message.text,
              style: const TextStyle(
                color: Colors.white,
              ),
            ),
          ),
          
          // 2. THE TINY TIMESTAMP ACCENT CAPTION
          if (formattedTime.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(
                left: isMe ? 0 : 16, 
                right: isMe ? 16 : 0, 
                bottom: 6,
              ),
              child: Text(
                formattedTime,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
    ),
  );
},
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "Discuss price, stopovers...",
                border: OutlineInputBorder(
             borderRadius: BorderRadius.circular(30.0),
             borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: _sendMessage),
              ),
                        
            ),
          ),
        ],
      ),
    );
  }
}