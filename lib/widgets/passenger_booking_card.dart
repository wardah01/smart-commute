import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';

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
    final normalizedStatus = status.toLowerCase();
    final isConfirmed = normalizedStatus == 'confirmed';
    final isDeclined = normalizedStatus == 'declined';

    return Card(
      color: AppColors.surfaceDark,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.backgroundDark,
                  child: Icon(
                    Icons.person,
                    color: AppColors.textDarkMuted,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RouteText(origin: origin, destination: destination),
                ),
                const SizedBox(width: 12),
                _StatusPill(text: status.toUpperCase(), color: statusColor),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.schedule,
                  color: AppColors.textDarkMuted,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    timeText,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Divider(height: 28, color: AppColors.borderDark),
            Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.backgroundDark,
                  child: Icon(
                    Icons.directions_car,
                    color: AppColors.textDarkMuted,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driverName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detailsText,
                        style: const TextStyle(
                          color: AppColors.textDarkMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!isDeclined) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  if (isConfirmed) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textDark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onChatPressed,
                        icon: const Icon(Icons.chat_bubble_outline, size: 17),
                        label: const Text(
                          'Chat',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textDarkMuted,
                        side: const BorderSide(color: AppColors.borderDark),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: onCancelPressed,
                      child: Text(
                        isConfirmed ? 'Cancel' : 'Cancel Booking',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RouteText extends StatelessWidget {
  final String origin;
  final String destination;

  const _RouteText({required this.origin, required this.destination});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          origin,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(
              Icons.arrow_downward,
              color: AppColors.textDarkMuted,
              size: 14,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                destination,
                style: const TextStyle(
                  color: AppColors.textDarkMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusPill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
