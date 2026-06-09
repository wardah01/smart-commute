import 'package:flutter/material.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/widgets/driver_ride_card.dart';
import 'package:smart_commute/widgets/request_icon_button.dart';


class PassengerRequestTile extends StatelessWidget {
  final String passengerName;
  final String seatsRequested;
  final String status;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback? onChat;
final RideModel ride;
  const PassengerRequestTile({
    super.key,
    required this.passengerName,
    required this.seatsRequested,
    required this.status,
    required this.onAccept,
    required this.onReject,
    this.onChat,
    required this.ride,
  });

  @override
  Widget build(BuildContext context) {
    if (status.toLowerCase() == 'declined') {
      return const SizedBox.shrink();
    }

    final isConfirmed = status.toLowerCase() == 'confirmed';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderDark),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.surfaceDark,
            child: Icon(Icons.person, size: 18, color: AppColors.textDarkMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  passengerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  isConfirmed ? 'Confirmed Passenger' : '$seatsRequested requested',
                  style: const TextStyle(
                    color: AppColors.textDarkMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isConfirmed)
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primary),
              onPressed: onChat,
            )
          else ...[
            RequestIconButton(
              icon: Icons.check,
              color: Colors.greenAccent,
              onPressed: onAccept,
            ),
            const SizedBox(width: 8),
            RequestIconButton(
              icon: Icons.close,
              color: Colors.redAccent,
              onPressed: onReject,
            ),
          ],
        ],
      ),
    );
  }
}
