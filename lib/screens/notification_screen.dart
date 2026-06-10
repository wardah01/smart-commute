import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_commute/models/notification_model.dart';
import 'package:smart_commute/widgets/notification_tile.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  static const String id = 'notification_screen';

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Checks if a timestamp matches the current calendar day
  bool _isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
           dateTime.month == now.month &&
           dateTime.day == now.day;
  }

  // Splits your incoming database list chronologically
  Map<String, List<NotificationModel>> _splitNotifications(List<NotificationModel> allNotifications) {
    final List<NotificationModel> todayList = [];
    final List<NotificationModel> earlierList = [];

    for (var notification in allNotifications) {
      if (_isToday(notification.timestamp)) {
        todayList.add(notification);
      } else {
        earlierList.add(notification);
      }
    }

    return {
      'today': todayList,
      'earlier': earlierList,
    };
  }

  // Converts a Timestamp object into a scannable "time ago" string representation
  String _convertToTimeAgo(DateTime dateTime) {
    final duration = DateTime.now().difference(dateTime);
    if (duration.inMinutes < 1) return 'Just now';
    if (duration.inMinutes < 60) return '${duration.inMinutes} min ago';
    if (duration.inHours < 24) return '${duration.inHours} hours ago';
    return '${duration.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Locked dark theme background token
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Explicit clean overrides
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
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
                // Fallback 1: Catch query failures or unbuilt composite index links
                if (snapshot.hasError) {
                  debugPrint("FIRESTORE STREAM ERROR: ${snapshot.error}");
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Error loading notifications.\nCheck your log console to generate your index link.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red.shade400, fontSize: 14, height: 1.5),
                      ),
                    ),
                  );
                }

                // Fallback 2: Stream loading progress display
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF22C55E)));
                }

                // Fallback 3: Gracefully catch clean empty collections maps
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 100.0),
                    child: _buildNoMoreNotificationsFooter(),
                  );
                }

                // Fallback 4: Null-safe document mapping protection loops
                List<NotificationModel> allNotifications = [];
                try {
                  allNotifications = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>? ?? {};
                    return NotificationModel(
                      notificationId: doc.id,
                      receiverId: data['receiverId'] ?? '',
                      title: data['title'] ?? 'Notification',
                      body: data['body'] ?? '',
                      type: data['type'] ?? 'default',
                      timestamp: data['timestamp'] != null
                          ? (data['timestamp'] as Timestamp).toDate()
                          : DateTime.now(),
                    );
                  }).toList();
                } catch (parsingError) {
                  debugPrint("MODEL DATA STRUCTURE PARSING ERROR: $parsingError");
                  return const Center(
                    child: Text(
                      'Data formatting mismatch error.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                // Process chronological sorting blocks live
                final splitData = _splitNotifications(allNotifications);
                final todayItems = splitData['today'] ?? [];
                final earlierItems = splitData['earlier'] ?? [];

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- TODAY DISPLAY REGION ---
                      if (todayItems.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildSectionHeader('TODAY'),
                        const SizedBox(height: 12),
                        ...todayItems.map((item) => NotificationTile(
                              title: item.title,
                              body: item.body,
                              type: item.type,
                              timeAgo: _convertToTimeAgo(item.timestamp),
                              isNew: true, // Highlights fresh active cards
                              onPrimaryPressed: () => _handlePrimaryAction(item),
                              onSecondaryPressed: () => _handleSecondaryAction(item),
                            )),
                      ],

                      // --- EARLIER DISPLAY REGION ---
                      if (earlierItems.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _buildSectionHeader('EARLIER'),
                        const SizedBox(height: 12),
                        ...earlierItems.map((item) => NotificationTile(
                              title: item.title,
                              body: item.body,
                              type: item.type,
                              timeAgo: _convertToTimeAgo(item.timestamp),
                              isNew: false,
                              onPrimaryPressed: () => _handlePrimaryAction(item),
                              onSecondaryPressed: () => _handleSecondaryAction(item),
                            )),
                      ],

                      const SizedBox(height: 40),
                      _buildNoMoreNotificationsFooter(),
                      const SizedBox(height: 32),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // --- COMPONENT LOGIC HANDLERS ---
  void _handlePrimaryAction(NotificationModel item) {
    if (item.type == 'seat_request') {
      debugPrint("Database Update: Accepting request matching ID ${item.notificationId}");
    } else if (item.type == 'trip_started') {
      debugPrint("Navigation: Pushing live location tracking map screen onto stack...");
    }
  }

  void _handleSecondaryAction(NotificationModel item) {
    if (item.type == 'seat_request') {
      debugPrint("Database Update: Declining request matching ID ${item.notificationId}");
    }
  }

  // --- SUB-ELEMENT REUSABLE RENDERS ---
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF757575), // Deep gray timeline contrast tone
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
      ),
    );
  }

  Widget _buildNoMoreNotificationsFooter() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: Color(0xFF161616), shape: BoxShape.circle),
            child: const Icon(Icons.notifications_off_outlined, size: 32, color: Color(0xFF282828)),
          ),
          const SizedBox(height: 16),
          const Text(
            'No more notifications',
            style: TextStyle(color: Color(0xFF383838), fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}