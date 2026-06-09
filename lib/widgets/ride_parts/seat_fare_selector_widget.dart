import 'package:flutter/material.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/simple_label_style.dart';

class SeatCounterCard extends StatefulWidget {
  final int maxSeats;
  final double farePerSeat;
  final ValueChanged<int>? onChanged;

  const SeatCounterCard({
    super.key,
    required this.maxSeats,
    required this.farePerSeat,
    this.onChanged,
  });

  @override
  State<SeatCounterCard> createState() => _SeatCounterCardState();
}

class _SeatCounterCardState extends State<SeatCounterCard> {
  late int seatCount;

  @override
  void initState() {
    super.initState();
    seatCount = widget.maxSeats > 0 ? 1 : 0;
    widget.onChanged?.call(seatCount);
  }

  void addSeat() {
    if (seatCount < widget.maxSeats) {
      setState(() {
        seatCount++;
        widget.onChanged?.call(seatCount);
      });
    }
  }

  void removeSeat() {
    if (seatCount > 1) {
      setState(() {
        seatCount--;
        widget.onChanged?.call(seatCount);
      });
    }
  }

  String get totalFare => 'PKR ${(seatCount * widget.farePerSeat).toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    final canAddSeat = widget.maxSeats > 0 && seatCount < widget.maxSeats;
    final canRemoveSeat = seatCount > 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.overlayDark),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3, // Ensures space is shared proportionally
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SELECT SEATS', style: simpleLabelStyle),
                const SizedBox(height: 12),
                Container(
                  width: 120, // Slimmer width
                  height: 40, // More compact height
                  decoration: BoxDecoration(
                    color: AppColors.overlayDarkSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.overlayDark),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StepButton(
                        icon: Icons.remove_circle_outline,
                        enabled: canRemoveSeat,
                        onTap: removeSeat,
                      ),
                      Text(
                        seatCount.toString(),
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _StepButton(
                        icon: Icons.add_circle_outline,
                        enabled: canAddSeat,
                        onTap: addSeat,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.maxSeats > 0
                      ? '${widget.maxSeats} seat${widget.maxSeats == 1 ? '' : 's'} available'
                      : 'No seats available',
                  style: const TextStyle(
                    color: AppColors.textDarkHint,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'TOTAL FARE',
                  style: TextStyle(
                    color: AppColors.textDarkSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                // FittedBox prevents the overflow by scaling the text down
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    totalFare,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'PKR ${widget.farePerSeat.toStringAsFixed(0)} × $seatCount',
                    style: const TextStyle(
                      color: AppColors.textDarkHint,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: enabled ? onTap : null,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(
        icon,
        size: 20,
        color: enabled ? AppColors.primary : AppColors.overlayDark,
      ),
    );
  }
}