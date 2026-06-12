import 'package:cloud_firestore/cloud_firestore.dart';

class TimeFormatter {
  static String formatTimestamp(dynamic firestoreTimestamp) {
    if (firestoreTimestamp == null) return '';
    
    DateTime dateTime;
    if (firestoreTimestamp is Timestamp) {
      dateTime = firestoreTimestamp.toDate();
    } else if (firestoreTimestamp is DateTime) {
      dateTime = firestoreTimestamp;
    } else {
      return '';
    }

    // Adjust to local time zone safely
    final localDateTime = dateTime.toLocal();
    final now = DateTime.now();
    
    // Format Hour and Minutes (e.g., 11:54 AM)
    final hour = localDateTime.hour > 12 ? localDateTime.hour - 12 : (localDateTime.hour == 0 ? 12 : localDateTime.hour);
    final minute = localDateTime.minute.toString().padLeft(2, '0');
    final amPm = localDateTime.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $amPm';

    // Check if it's today, yesterday, or older
    final today = DateTime(now.year, now.month, now.day);
    final compareDate = DateTime(localDateTime.year, localDateTime.month, localDateTime.day);

    if (compareDate == today) {
      return timeStr;
    } else if (compareDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      // Return date for older messages (e.g., 12 Jun)
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${localDateTime.day} ${months[localDateTime.month - 1]}';
    }
  }
}