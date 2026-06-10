import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_commute/screens/notification_screen.dart'; // Make sure this path is correct!

class NotificationBadgeIcon extends StatelessWidget {
  final Color iconColor;

  const NotificationBadgeIcon({
    super.key,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    if (currentUserId.isEmpty) {
      return IconButton(
        icon: Icon(Icons.notifications_outlined, color: iconColor),
        onPressed: () => Navigator.pushNamed(context, NotificationScreen.id),
      );
    }

  return StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection('notifications')
      .where('receiverId', isEqualTo: currentUserId)
      .where('isRead', isEqualTo: false) // <-- Tells Firestore to ONLY listen for unread ones
      .snapshots(),
  builder: (context, snapshot) {
    // If there's an error, no data, or the unread list length is 0 -> Show normal icon
    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return IconButton(
        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
        onPressed: () => Navigator.pushNamed(context, NotificationScreen.id),
      );
    }

    // Otherwise, unread items exist! Render the Stack with the red indicator dot
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () => Navigator.pushNamed(context, NotificationScreen.id),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.red, // The live unread notification badge dot
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  },
   );
  }
}