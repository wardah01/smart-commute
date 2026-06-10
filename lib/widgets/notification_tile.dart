import 'package:flutter/material.dart';

class NotificationTile extends StatelessWidget {
  final String title;
  final String body;
  final String type; 
  final String timeAgo;
  final bool isNew;
  final VoidCallback? onPrimaryPressed;   
  final VoidCallback? onSecondaryPressed; 

  const NotificationTile({
    super.key,
    required this.title,
    required this.body,
    required this.type,
    required this.timeAgo,
    this.isNew = false,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  @override
  Widget build(BuildContext context) {

    Widget leadingIcon;
    switch (type) {
      case 'booking_accepted':
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: const Color(0xFF22C55E).withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF22C55E), size: 22),
        );
        break;
      case 'seat_request':
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: Color(0xFF2C2C2C), shape: BoxShape.circle),
          child: const Icon(Icons.person_outline_rounded, color: Color(0xFF8E8E93), size: 22),
        );
        break;
      case 'trip_started':
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: const Color(0xFFEF4444).withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.drive_eta_rounded, color: Color(0xFFEF4444), size: 22), // Matching your screenshot icon style
        );
        break;
      default:
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: Color(0xFF2C2C2C), shape: BoxShape.circle),
          child:  Icon(Icons.accessibility, color: Color(0xFF757575), size: 22),
        );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A), // Your precise dark grey card surface tint
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF262626), width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leadingIcon,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Line (Handles the "New" text placement)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    if (isNew && type == 'booking_accepted')
                      const Text('New', style: TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                // Body text payload
                Text(body, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 13, height: 1.4)),
                
                // 2. DYNAMICALLY INJECT ACTION ROW SUB-COMPONENTS
                if (type == 'seat_request') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildPillButton('Accept', const Color(0xFF22C55E), Colors.black, onPrimaryPressed),
                      const SizedBox(width: 10),
                      _buildPillButton('Decline', const Color(0xFF2C2C2C), Colors.white, onSecondaryPressed),
                    ],
                  ),
                ],
                if (type == 'trip_started') ...[
                  const SizedBox(height: 12),
                  _buildTrackButton(onPrimaryPressed),
                ],

                const SizedBox(height: 10),
                // Static Timestamp Line
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF757575)),
                    const SizedBox(width: 4),
                    Text(timeAgo, style: const TextStyle(color: Color(0xFF757575), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Action Button Helpers
  Widget _buildPillButton(String label, Color bg, Color text, VoidCallback? action) {
    return ElevatedButton(
      onPressed: action,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  Widget _buildTrackButton(VoidCallback? action) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF2C2C2C), width: 1.2),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on_outlined, color: Color(0xFF22C55E), size: 16),
            SizedBox(width: 6),
            Text('Track Location', style: TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}