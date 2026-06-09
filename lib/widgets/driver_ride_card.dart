import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';

class DriverRideCard extends StatelessWidget {
  final String origin;
  final String destination;
  final String timeText;
  final int totalSeats;
  final int seatsRemaining;
  final List<Widget> requestList;

  const DriverRideCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.timeText,
    required this.totalSeats,
    required this.seatsRemaining,
    required this.requestList,
  });

  @override
  Widget build(BuildContext context) {
    final requestCount = requestList.length;
    final requestText = requestCount == 1
        ? '1 request'
        : '$requestCount requests';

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
                    Icons.directions_car,
                    color: AppColors.textDarkMuted,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RouteText(origin: origin, destination: destination),
                ),
                const SizedBox(width: 12),
                _InfoPill(
                  text: '$seatsRemaining/$totalSeats seats',
                  icon: Icons.event_seat,
                ),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'PASSENGER REQUESTS',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  requestText,
                  style: const TextStyle(
                    color: AppColors.textDarkMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (requestList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.backgroundDark.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: const Text(
                  'No pending requests for this ride yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textDarkHint,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              Column(children: requestList),
          ],
        ),
      ),
    );
  }
}

class DriverRequestTile extends StatelessWidget {
  final String passengerName;
  final String seatsRequested;
  final String status;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback? onChat;

  const DriverRequestTile({
    super.key,
    required this.passengerName,
    required this.seatsRequested,
    required this.status,
    required this.onAccept,
    required this.onReject,
    this.onChat,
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
            _RequestIconButton(
              icon: Icons.check,
              color: Colors.greenAccent,
              onPressed: onAccept,
            ),
            const SizedBox(width: 8),
            _RequestIconButton(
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

class _InfoPill extends StatelessWidget {
  final String text;
  final IconData icon;

  const _InfoPill({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 15),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _RequestIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: 38,
      child: IconButton(
        style: IconButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.12),
          foregroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: color.withValues(alpha: 0.35)),
          ),
        ),
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 20),
        onPressed: onPressed,
      ),
    );
  }
}
