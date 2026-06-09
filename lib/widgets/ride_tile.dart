import 'package:flutter/material.dart';
import 'package:smart_commute/models/booking_model.dart';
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

  const RideTile({
    super.key,
    required this.ride,
    this.onBookRide,
  });

  @override
  State<RideTile> createState() => _RideTileState();
}

class _RideTileState extends State<RideTile> {
  late final Future<VehicleModel?> _vehicleFuture;
  int _selectedSeats = 1;

  @override
  void initState() {
    super.initState();
    _vehicleFuture = VehicleService.fetchVehicleForRide(widget.ride);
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        tilePadding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        collapsedBackgroundColor: AppColors.surfaceDark,
        backgroundColor: AppColors.surfaceDark,
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.primary,
        title: Column(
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                      '${widget.ride.seatsRemaining} seat${widget.ride.seatsRemaining > 1 ? 's' : ''} left',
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
          SeatCounterCard(
            maxSeats: widget.ride.seatsRemaining,
            farePerSeat: widget.ride.pricePerPassenger,
            onChanged: (value) {
              _selectedSeats = value;
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, ChatScreen.id),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text(
                'CHAT WITH DRIVER',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: 'BOOK RIDE',
              onPressed: _bookRide,
              
            
            ),
          ),
        ],
      ),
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
        const SnackBar(content: Text('Requested seats exceed available capacity!')),
      );
      return;
    }

    // Updated to match your new model requirements
    final booking = BookingModel(
      bookingId: '',
      rideId: widget.ride.rideId,
      leavingFrom: widget.ride.leavingFrom,
      goingTo: widget.ride.goingTo,
      passengerId: passengerId,
      driverId: widget.ride.driverId,
      status: 'pending', // FIXED: Correct initial status string
      seatsBooked: _selectedSeats,
      totalPrice: widget.ride.pricePerPassenger * _selectedSeats,
      // FIXED: Removed 'bookedAt' from here because Firestore handles it on server side
    );

    try {
      // FIXED: Called the correct method name 'createBookingRequest'
      await BookingService().createBookingRequest(booking);
      
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking request sent to driver successfully.')),
      );

      widget.onBookRide?.call();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    }
  }
  

}
