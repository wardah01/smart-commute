import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';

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
          decoration: BoxDecoration(color: const Color(0xFF22C55E).withValues(alpha: 0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF22C55E), size: 22),
        );
        break;
      case 'seat_request':
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: AppColors.backgroundDark, shape: BoxShape.circle),
          child: const Icon(Icons.person_outline_rounded, color: AppColors.textDarkMuted, size: 22),
        );
        break;
      case 'trip_started':
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: const Icon(Icons.drive_eta_rounded, color: AppColors.primary, size: 22),
        );
        break;
      default:
        leadingIcon = Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: AppColors.backgroundDark, shape: BoxShape.circle),
          child: const Icon(Icons.notifications_none, color: AppColors.textDarkMuted, size: 22),
        );
    }

    return Card(
      color: AppColors.surfaceDark,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                      Expanded(
                        child: Text(
                          title, 
                          style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      if (isNew && type == 'booking_accepted') ...[
                        const SizedBox(width: 8),
                        const Text('New', style: TextStyle(color: Color(0xFF22C55E), fontWeight: FontWeight.w600, fontSize: 12)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Body text payload
                  Text(body, style: const TextStyle(color: AppColors.textDarkMuted, fontSize: 13, height: 1.4)),
                  
                  // 2. DYNAMICALLY INJECT ACTION ROW SUB-COMPONENTS
                  if (type == 'seat_request') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildPillButton('Accept', const Color(0xFF22C55E), Colors.white, onPrimaryPressed),
                        const SizedBox(width: 10),
                        _buildPillButton('Decline', AppColors.backgroundDark, AppColors.textDark, onSecondaryPressed),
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
                      const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textDarkSoft),
                      const SizedBox(width: 4),
                      Text(timeAgo, style: const TextStyle(color: AppColors.textDarkSoft, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
          border: Border.all(color: AppColors.primary, width: 1.2),
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on_outlined, color: AppColors.primary, size: 16),
            SizedBox(width: 6),
            Text('Track Location', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
