import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/booking_model.dart';
import 'package:smart_commute/screens/conversation_screen.dart';
import 'package:smart_commute/services/notification_service.dart';
import 'package:smart_commute/services/vehicle_service.dart';
import 'package:smart_commute/services/booking_service.dart';
import 'package:smart_commute/services/auth_service.dart';
import 'package:smart_commute/widgets/ride_parts/stopovers_widget.dart';
import 'package:smart_commute/widgets/ride_parts/vehicle_info_widget.dart';
import 'package:smart_commute/widgets/ride_parts/driver_note_widget.dart';
import 'package:smart_commute/widgets/ride_parts/seat_fare_selector_widget.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/models/vehicle_model.dart';
import 'package:smart_commute/screens/chat_screen.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/app_loader.dart';
import 'package:smart_commute/widgets/custom_button.dart';

class RideTile extends StatefulWidget {
  final RideModel ride;
  final VoidCallback? onBookRide;

  const RideTile({super.key, required this.ride, this.onBookRide});

  @override
  State<RideTile> createState() => _RideTileState();
}

class _RideTileState extends State<RideTile> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  late final Future<VehicleModel?> _vehicleFuture;
  int _selectedSeats = 1;

  @override
  void initState() {
    super.initState();
    _vehicleFuture = VehicleService.fetchVehicleForRide(widget.ride);
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> _rideStream() {
    return _db.collection('rides').doc(widget.ride.rideId).snapshots();
  }

  int _seatsRemainingFromRide(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return (data?['seatsRemaining'] as num?)?.toInt() ?? widget.ride.seatsRemaining;
  }
 

void _navigateToConversation({
  required String bookingId,
  required String driverId,
  required String passengerId,
  required String driverName,
  required String passengerName,
}) {
  final User? fbUser = FirebaseAuth.instance.currentUser;
  if (fbUser == null || fbUser.uid.isEmpty) return;

  Navigator.pushNamed(
    context,
    ConversationScreen.id,
    arguments: {
      'bookingId': bookingId,
      'currentUserId': fbUser.uid,
      'driverId': driverId,
      'passengerId': passengerId,
      'driverName': driverName,
      'passengerName': passengerName,
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final driverName = widget.ride.driverName.isNotEmpty
        ? widget.ride.driverName
        : 'Driver';
    final fareText = 'PKR ${widget.ride.pricePerPassenger.toStringAsFixed(0)}';

    return Card(
      color: AppColors.surfaceDark,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        tilePadding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        collapsedBackgroundColor: AppColors.surfaceDark,
        backgroundColor: AppColors.surfaceDark,
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.primary,
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _rideStream(),
          builder: (context, snapshot) {
            final liveSeatsRemaining = snapshot.hasData && snapshot.data!.exists
                ? _seatsRemainingFromRide(snapshot.data!)
                : widget.ride.seatsRemaining;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.backgroundDark,
                            child: const Icon(
                              Icons.person,
                              color: AppColors.textDarkMuted,
                              size: 24,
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
                                    color: AppColors.textDark,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        fareText,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.ride.time,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '···',
                        style: TextStyle(
                          color: AppColors.textDarkSoft,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      widget.ride.date,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.event_seat,
                          color: AppColors.textDarkMuted,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$liveSeatsRemaining seat${liveSeatsRemaining == 1 ? '' : 's'} left',
                          style: const TextStyle(
                            color: AppColors.textDarkMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'DETAILS',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        trailing: const SizedBox.shrink(),
        subtitle: null,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: FutureBuilder<VehicleModel?>(
              future: _vehicleFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const AppLoader(
                    size: 22,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  );
                }

                final vehicle = snapshot.data;
                return VehicleInfoWidget(vehicle: vehicle);
              },
            ),
          ),
          if (widget.ride.stopovers.isNotEmpty) ...[
            const SizedBox(height: 12),
            StopOversWidget(stopovers: widget.ride.stopovers),
          ],
          if (widget.ride.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            DriverNoteWidget(note: widget.ride.notes),
          ],
          const SizedBox(height: 16),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _rideStream(),
            builder: (context, snapshot) {
              final liveSeatsRemaining = snapshot.hasData && snapshot.data!.exists
                  ? _seatsRemainingFromRide(snapshot.data!)
                  : widget.ride.seatsRemaining;

              return SeatCounterCard(
                maxSeats: liveSeatsRemaining,
                farePerSeat: widget.ride.pricePerPassenger,
                onChanged: (value) {
                  _selectedSeats = value;
                },
              );
            },
          ),
          const SizedBox(height: 16),
          _buildRequestButton(),
        ],
      ),
    );
  }

  Stream<String?> _bookingStatusStream() {
    final passengerId = AuthService().getCurrentUserId();
    if (passengerId == null || passengerId.isEmpty) {
      return Stream.value(null);
    }

    return _db
        .collection('bookings')
        .where('passengerId', isEqualTo: passengerId)
        .where('rideId', isEqualTo: widget.ride.rideId)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;

          final statuses = snapshot.docs.map((doc) {
            final data = doc.data();
            return (data['status'] ?? '').toString().toLowerCase();
          }).toList();

          if (statuses.contains('confirmed')) {
            return 'confirmed';
          }

          if (statuses.contains('pending')) {
            return 'pending';
          }

          if (statuses.contains('declined')) {
            return 'declined';
          }

          return statuses.first;
        });
  }

  Widget _buildRequestButton() {
    return StreamBuilder<String?>(
      stream: _bookingStatusStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppLoader(padding: EdgeInsets.symmetric(vertical: 12));
        }

        final status = snapshot.data;

        if (status == 'pending') {
          return _DisabledRequestButton(
            text: 'Request Pending...',
            icon: Icons.hourglass_empty,
          );
        }

        if (status == 'declined') {
          return _DisabledRequestButton(
            text: 'Request Declined',
            icon: Icons.block,
            color: Colors.redAccent,
          );
        }

        if (status == 'confirmed') {
          return SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                // Fetch current passenger ID
                final passengerId = AuthService().getCurrentUserId();
                if (passengerId == null || passengerId.isEmpty) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User session expired. Please log in again.')),
                  );
                  return;
                }

        
                final userDoc = await _db.collection('users').doc(passengerId).get();
                final userData = userDoc.data();
                final firstName = (userData?['firstName'] ?? '').toString().trim();
                final lastName = (userData?['lastName'] ?? '').toString().trim();
                final passengerName = '$firstName $lastName'.trim().isEmpty 
                    ? 'Passenger' 
                    : '$firstName $lastName'.trim();

                if (!mounted) return;

                _navigateToConversation(
                  bookingId: widget.ride.rideId,
                  driverId: widget.ride.driverId,
                  passengerId: passengerId,
                  driverName: widget.ride.driverName.isNotEmpty ? widget.ride.driverName : 'Driver',
                  passengerName: passengerName,
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text(
                'Chat with Driver',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          child: CustomButton(text: 'Request a Seat', onPressed: _bookRide),
        );
      },
    );
  }

  Future<void> _bookRide() async {
    final passengerId = AuthService().getCurrentUserId();
    if (passengerId == null || passengerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to book a ride.')),
      );
      return;
    }

    // Defensive validation check
    if (_selectedSeats > widget.ride.seatsRemaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Requested seats exceed available capacity!'),
        ),
      );
      return;
    }

    final booking = BookingModel(
      bookingId: '',
      rideId: widget.ride.rideId,
      leavingFrom: widget.ride.leavingFrom,
      goingTo: widget.ride.goingTo,
      passengerId: passengerId,
      driverId: widget.ride.driverId,
      status: 'pending', 
      seatsBooked: _selectedSeats,
      totalPrice: widget.ride.pricePerPassenger * _selectedSeats,
    );

    try {
      // 1. Submit the booking data to Firestore
      await BookingService().createBookingRequest(booking);

      // 2. Safely fetch the current passenger's actual name for the context message
      String passengerName = 'Passenger';
      try {
        final userDoc = await _db.collection('users').doc(passengerId).get();
        final userData = userDoc.data();
        if (userData != null) {
          final firstName = (userData['firstName'] ?? '').toString().trim();
          final lastName = (userData['lastName'] ?? '').toString().trim();
          passengerName = '$firstName $lastName'.trim();
          if (passengerName.isEmpty) passengerName = 'Passenger';
        }
      } catch (nameError) {
        debugPrint("Notification name fetch fallback triggered: $nameError");
      }

      // 3. Send out the context-aware alert to the driver instantly
      debugPrint("→ Routing notification payload to Driver ID: ${widget.ride.driverId}");
      await NotificationService.sendNotification(
        receiverId: widget.ride.driverId,
        type: 'seat_requested',
        passengerName: passengerName,
        driverName: widget.ride.driverName.isNotEmpty ? widget.ride.driverName : 'Driver',
        origin: widget.ride.leavingFrom,
        destination: widget.ride.goingTo,
        seatsCount: _selectedSeats,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking request sent to driver successfully.'),
        ),
      );

      widget.onBookRide?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
    }
  }
}
class _DisabledRequestButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;

  const _DisabledRequestButton({
    required this.text,
    required this.icon,
    this.color = AppColors.textDarkMuted,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: null,
        icon: Icon(icon),
        label: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          disabledForegroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.35)),
          backgroundColor: color.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
