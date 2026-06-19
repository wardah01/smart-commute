import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/services/notification_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/string_extentions.dart';
import 'package:smart_commute/widgets/seats_info_pill.dart';


class DriverRideCard extends StatelessWidget {
  final String origin;
  final String destination;
  final String timeText;
  final int totalSeats;
  final int seatsRemaining;
  final List<Widget> requestList;
  final RideModel ride;

  const DriverRideCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.timeText,
    required this.totalSeats,
    required this.seatsRemaining,
    required this.requestList,
    required this.ride,
  });

  // Helper method to handle database changes and notifications smoothly
Future<void> _updateRideStatusAndNotify({
    required String rideId,
    required String targetStatus,
    required String notificationType,
  }) async {
    try {
      debugPrint("→ Updating rideStatus to '$targetStatus' for rideId: $rideId");
      
      // 1. Update unified status field in Firestore
      await FirebaseFirestore.instance
          .collection('rides')
          .doc(rideId)
          .update({'rideStatus': targetStatus});
      debugPrint("✓ Ride status successfully updated in Firestore");

      // 2. Fetch all passengers holding confirmed bookings for this trip
      final bookingsSnapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('rideId', isEqualTo: rideId)
          .where('status', isEqualTo: 'confirmed')
          .get();

      // 3. Distribute rich notifications to passengers sequentially
      for (var doc in bookingsSnapshot.docs) {
        final bookingData = doc.data();
        final passengerId = bookingData['passengerId'] ?? '';
        
        if (passengerId.isNotEmpty) {
          debugPrint("→ Dispatching rich notification to passenger: $passengerId");
          
          await NotificationService.sendNotification(
            receiverId: passengerId,
            type: notificationType,
            passengerName: bookingData['passengerName'] ?? 'Passenger',
            driverName: ride.driverName,
            origin: ride.leavingFrom,
            destination: ride.goingTo,
            seatsCount: bookingData['seatsBooked'] ?? 1,
          );
          
          debugPrint("✓ Rich notification delivered to $passengerId");
        }
      }
    } catch (e) {
      debugPrint("✗ EXCEPTION in ride lifecycle update flow: $e");
    }
  }
  @override
  Widget build(BuildContext context) {
    final requestCount = requestList.length;
    final requestText = requestCount == 1 ? '1 request' : '$requestCount requests';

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
                InfoPill(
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
            const SizedBox(height: 16),
            
            // Render view dynamically using our unified string field
            if (ride.rideStatus.toLowerCase() == 'started') ...[
              // Red FINISH RIDE pill
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: () async {
                    await _updateRideStatusAndNotify(
                      rideId: ride.rideId,
                      targetStatus: 'completed',
                      notificationType: 'trip_completed',
                     
                    );
                  },
                  child: const Text(
                    'FINISH RIDE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ] else if (ride.rideStatus.toLowerCase() == 'completed') ...[
              // Grey Trip Completed container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Trip Completed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ] else ...[
              // Green START RIDE pill (for default state: 'available')
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: () async {
                    await _updateRideStatusAndNotify(
                      rideId: ride.rideId,
                      targetStatus: 'started',
                      notificationType: 'trip_started',
                   
                    );
                  },
                  child: const Text(
                    'START RIDE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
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
          origin.toString().toTitleCase(),
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        const Icon(
          Icons.arrow_downward,
          color: AppColors.textDarkMuted,
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          destination.toString().toTitleCase(),
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}