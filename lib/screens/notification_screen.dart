import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_commute/models/notification_model.dart';
import 'package:smart_commute/services/notification_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/app_loader.dart';
import 'package:smart_commute/widgets/notification_tile.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  static const String id = 'notification_screen';

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    debugPrint("=== SCREEN BUILD TRIGGERED ===");
    debugPrint("Logged-in User UID listening to stream: '$_currentUserId'");

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _currentUserId.isEmpty
          ? const Center(
              child: Text(
                'User session not found.',
                style: TextStyle(color: Colors.white),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .where('receiverId', isEqualTo: _currentUserId)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                debugPrint("--- STREAM ON-DATA EVENT ---");

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: AppLoader());
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return _buildNoMoreNotificationsFooter();
                }

                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  final unreadDocs = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>?;
                    return data != null && data['isRead'] == false;
                  }).toList();

                  if (unreadDocs.isNotEmpty) {
                    try {
                      final WriteBatch batch = FirebaseFirestore.instance
                          .batch();
                      for (var doc in unreadDocs) {
                        batch.update(doc.reference, {'isRead': true});
                      }
                      await batch.commit();
                      debugPrint(
                        "Successfully marked ${unreadDocs.length} alerts as read!",
                      );
                    } catch (e) {
                      debugPrint(
                        "Error updating unread notification status: $e",
                      );
                    }
                  }
                });

                final List<NotificationModel> todayItems = [];
                final List<NotificationModel> earlierItems = [];

                for (var doc in docs) {
                  final model = NotificationModel.fromFirestore(doc);

                  final now = DateTime.now();
                  bool isToday =
                      model.timestamp.year == now.year &&
                      model.timestamp.month == now.month &&
                      model.timestamp.day == now.day;

                  if (isToday) {
                    todayItems.add(model);
                  } else {
                    earlierItems.add(model);
                  }
                }

                return ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  children: [
                    if (todayItems.isNotEmpty) ...[
                      const Text(
                        'TODAY',
                        style: TextStyle(
                          color: Color(0xFF757575),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...todayItems.map((item) {
                        final String docId = item.id;

                        return Dismissible(
                          key: Key(docId),
                          direction: DismissDirection.endToStart,
                          background: _buildDeleteBackground(),
                          onDismissed: (direction) {
                            // Trigger the database deletion
                            NotificationService.deleteNotification(docId);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: NotificationTile(
                              notification: item,
                              timeAgo: 'Update',
                            ),
                          ),
                        );
                      }),
                    ],
                    if (earlierItems.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text(
                        'EARLIER',
                        style: TextStyle(
                          color: Color(0xFF757575),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...earlierItems.map((item) {
                        // Safely extract the document ID whether 'item' is a QueryDocumentSnapshot or a Map
                        final String docId = item.id;

                        return Dismissible(
                          key: Key(docId),
                          direction: DismissDirection.endToStart,
                          background: _buildDeleteBackground(),
                          onDismissed: (direction) {
                            // Trigger the database deletion
                            NotificationService.deleteNotification(docId);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: NotificationTile(
                              notification: item,
                              timeAgo: 'Past',
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                );
              },
            ),
    );
  }

  Widget _buildNoMoreNotificationsFooter() {
    return const Center(
      child: Text('No notifications yet', style: TextStyle(color: Colors.grey)),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24.0),
      margin: const EdgeInsets.only(
        bottom: 12.0,
      ), // Aligns perfectly with the tile padding
      decoration: BoxDecoration(
        color: Colors.red.shade300,
        borderRadius: BorderRadius.circular(
          16,
        ), // Premium rounded modern app look
      ),
      child: Icon(
        Icons.delete_outline_rounded,
        color: Colors.red.shade700,
        size: 26,
      ),
    );
  }
}
