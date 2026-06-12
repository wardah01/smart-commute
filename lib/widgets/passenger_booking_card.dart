import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/string_extentions.dart';

class PassengerBookingCard extends StatelessWidget {
  final String origin;
  final String destination;
  final String timeText;
  final String status;
  final String driverName;
  final String detailsText;
  final Color statusColor;
  final VoidCallback? onChatPressed;
  final VoidCallback? onCancelPressed;

  const PassengerBookingCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.timeText,
    required this.status,
    required this.driverName,
    required this.detailsText,
    required this.statusColor,
    this.onChatPressed,
    this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isConfirmed = status.toLowerCase() == 'confirmed';
    final bool isDeclined = status.toLowerCase() == 'declined';

    return Card(
      color: AppColors.surfaceDark,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Route & Status Badge
            Row(
              children: [
                Text(
                  origin.toString().toTitleCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textDark,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.0),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.textDarkMuted,
                  ),
                ),
                Text(
                  destination.toString().toTitleCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              timeText,
              style: const TextStyle(
                color: AppColors.textDarkMuted,
                fontSize: 12,
              ),
            ),

            const Divider(height: 24, color: Colors.white10),

            // Row 2: Driver Meta Data
            Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.backgroundDark,
                  child: Icon(Icons.person, color: AppColors.textDarkMuted),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driverName.toString().toTitleCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detailsText,
                      style: const TextStyle(
                        color: AppColors.textDarkMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Row 3: Action Controls
            if (isDeclined)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.02),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  "This booking is no longer available",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              )
            else
              Row(
                children: [
                  if (isConfirmed) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: onChatPressed,
                        icon: const Icon(Icons.chat, size: 16),
                        label: const Text(
                          "Chat",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textDarkMuted,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
              
                      onPressed: onCancelPressed,
                      child: Text(
                        isConfirmed ? "Cancel" : "Cancel Booking",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
