import 'package:flutter/material.dart';
import 'package:smart_commute/models/notification_model.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/string_extentions.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final String timeAgo;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    Widget leadingIcon;
    String displayTitle = '';
    String displayBody = '';

   

    switch (notification.type) {
      case 'seat_requested':
        leadingIcon = const Icon(Icons.person_outline_rounded, color: AppColors.primary, size: 22);
        displayTitle = 'New Seat Request';
        displayBody = '${notification.passengerName} requested ${notification.seatsCount} seat(s) from ${notification.origin.toString().toTitleCase()} to ${notification.destination.toString().toTitleCase()}.';
        break;

      case 'booking_accepted':
        leadingIcon = const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF22C55E), size: 22);
        displayTitle = 'Ride Request Accepted';
        displayBody = '${notification.driverName} accepted your ride request from ${notification.origin.toString().toTitleCase()} to ${notification.destination.toString().toTitleCase()}.';
        break;

      case 'booking_declined':
        leadingIcon = const Icon(Icons.cancel_outlined, color: Colors.redAccent, size: 22);
        displayTitle = 'Ride Request Declined';
        displayBody = '${notification.driverName} declined your ride request from ${notification.origin.toString().toTitleCase()} to ${notification.destination.toString().toTitleCase()}.';
        break;

      case 'trip_started':
        leadingIcon = const Icon(Icons.drive_eta_rounded, color: AppColors.primary, size: 22);
        displayTitle = 'Trip Started';
        displayBody = '${notification.driverName} has started the trip from ${notification.origin.toString().toTitleCase()} to ${notification.destination.toString().toTitleCase()}.';
        break;
      case 'trip_completed':
        leadingIcon = const Icon(Icons.stars_rounded, color: Color(0xFF22C55E), size: 22); // Vibrant green star/badge icon
        displayTitle = 'Trip Completed';
        displayBody = 'You have safely arrived at ${notification.destination.toString().toTitleCase()}. Thank you for traveling with ${notification.driverName}!';
        break;

      default:
        leadingIcon = const Icon(Icons.notifications_none, color: Colors.grey, size: 22);
        displayTitle = 'Notification Update';
        displayBody = 'New update regarding your route from ${notification.origin.toString().toTitleCase()} to ${notification.destination.toString().toTitleCase()}.';
    }

    return Card(
      color: AppColors.surfaceDark,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.black, child: leadingIcon),
        title: Text(displayTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(displayBody, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ),
    );
  }
}