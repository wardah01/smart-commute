import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/models/booking_model.dart';
import 'package:smart_commute/models/ride_model.dart';
import 'package:smart_commute/screens/chat_screen.dart';
import 'package:smart_commute/screens/conversation_screen.dart';
import 'package:smart_commute/services/auth_service.dart';
import 'package:smart_commute/services/booking_service.dart';
import 'package:smart_commute/services/notification_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/app_loader.dart';
import 'package:smart_commute/widgets/app_drawer.dart';
import 'package:smart_commute/widgets/driver_ride_card.dart';
import 'package:smart_commute/widgets/notification_badge_icon.dart';
import 'package:smart_commute/widgets/passenger_booking_card.dart';
import 'package:smart_commute/widgets/passenger_request_tile.dart';

class ActivityScreen extends StatefulWidget {
  static const String id = 'activity_screen';
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final BookingService _bookingService = BookingService();

  String? get _currentUserId => AuthService().getCurrentUserId();

  Stream<List<BookingModel>> _passengerBookingsStream() {
    final userId = _currentUserId;
    if (userId == null) return Stream.value([]);

    return _db
        .collection('bookings')
        .where('passengerId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs.map((doc) {
            return BookingModel.fromMap(doc.data(), doc.id);
          }).toList();

          bookings.sort((a, b) {
            return _bookingTime(b).compareTo(_bookingTime(a));
          });

          return bookings;
        });
  }

  Stream<List<RideModel>> _driverRidesStream() {
    final userId = _currentUserId;
    if (userId == null) return Stream.value([]);

    return _db
        .collection('rides')
        .where('driverId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final rides = snapshot.docs.map((doc) {
            return RideModel.fromMap(doc.data(), doc.id);
          }).toList();

          rides.sort((a, b) {
            return _rideTime(b).compareTo(_rideTime(a));
          });
          return rides;
        });
  }

  Stream<List<BookingModel>> _driverBookingsStream() {
    final userId = _currentUserId;
    if (userId == null) return Stream.value([]);

    return _db
        .collection('bookings')
        .where('driverId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs.map((doc) {
            return BookingModel.fromMap(doc.data(), doc.id);
          }).toList();

          bookings.sort((a, b) {
            return _bookingTime(b).compareTo(_bookingTime(a));
          });

          return bookings;
        });
  }

  DateTime _bookingTime(BookingModel booking) {
    return booking.bookedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  DateTime _rideTime(RideModel ride) {
    return ride.createdAt?.toDate() ?? ride.departureTime.toDate();
  }

  DateTime _latestDriverActivityTime(
    RideModel ride,
    List<BookingModel> bookings,
  ) {
    final rideBookings = bookings.where((booking) {
      return booking.rideId == ride.rideId;
    }).toList();

    if (rideBookings.isEmpty) {
      return _rideTime(ride);
    }

    rideBookings.sort((a, b) {
      return _bookingTime(b).compareTo(_bookingTime(a));
    });

    return _bookingTime(rideBookings.first);
  }

  Future<RideModel?> _fetchRide(String rideId) async {
    if (rideId.isEmpty) return null;

    final doc = await _db.collection('rides').doc(rideId).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;

    return RideModel.fromMap(data, doc.id);
  }

  Future<String> _fetchUserName(String userId) async {
    if (userId.isEmpty) return 'Passenger';

    final doc = await _db.collection('users').doc(userId).get();
    final data = doc.data();
    if (data == null) return 'Passenger';

    final firstName = (data['firstName'] ?? '').toString().trim();
    final lastName = (data['lastName'] ?? '').toString().trim();
    final fullName = '$firstName $lastName'.trim();

    return fullName.isEmpty ? 'Passenger' : fullName;
  }

  String _rideTimeText(RideModel ride) {
    return '${ride.date} at ${ride.time}';
  }

  String _bookingDetailsText(BookingModel booking) {
    final seatWord = booking.seatsBooked == 1 ? 'seat' : 'seats';
    final price = booking.totalPrice.toStringAsFixed(0);

    return '${booking.seatsBooked} $seatWord - PKR $price';
  }

  String _displayStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Confirmed';
      case 'declined':
        return 'Declined';
      default:
        return status.isEmpty ? 'Pending' : status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.greenAccent;
      case 'declined':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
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

  Future<void> _acceptBooking(BookingModel booking) async {
    debugPrint("✓ ACCEPT BOOKING TRIGGERED | Booking ID: ${booking.bookingId}");
    debugPrint("✓ Passenger ID (receiverId): ${booking.passengerId}");

    if (booking.passengerId.isEmpty) {
      debugPrint("✗ ERROR: receiverId is empty! Notification aborted.");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking data incomplete. Cannot accept.'),
        ),
      );
      return;
    }

    try {
      debugPrint("→ Calling BookingService.acceptBookingRequest()");
      await _bookingService.acceptBookingRequest(
        booking.bookingId,
        booking.rideId,
        booking.seatsBooked,
      );
      debugPrint("✓ Booking service success");

      // Fetch ride metadata to populate context parameters
      final ride = await _fetchRide(booking.rideId);
      final passengerName = await _fetchUserName(booking.passengerId);

      // → Calling updated rich contextual NotificationService
      debugPrint("→ Calling NotificationService.sendNotification()");
      await NotificationService.sendNotification(
        receiverId: booking.passengerId,
        type: 'booking_accepted',
        passengerName: passengerName,
        driverName: ride?.driverName ?? 'Driver',
        origin: booking.leavingFrom,
        destination: booking.goingTo,
        seatsCount: booking.seatsBooked,
      );
      debugPrint(
        "✓ Contextual notification sent to passenger: ${booking.passengerId}",
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking confirmed & passenger notified.'),
        ),
      );
    } catch (e) {
      debugPrint("✗ EXCEPTION: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _rejectBooking(String bookingId, String passengerId) async {
    debugPrint("✓ REJECT BOOKING TRIGGERED | Booking ID: $bookingId");
    debugPrint("✓ Passenger ID (receiverId): $passengerId");

    if (passengerId.isEmpty) {
      debugPrint("✗ ERROR: receiverId is empty! Notification aborted.");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking data incomplete. Cannot reject.'),
        ),
      );
      return;
    }

    try {
      // Fetch booking item first to grab route info before it gets modified/hidden
      final bookingSnapshot = await _db
          .collection('bookings')
          .doc(bookingId)
          .get();
      final bookingData = bookingSnapshot.data() ?? {};

      debugPrint("→ Calling BookingService.rejectBookingRequest()");
      await _bookingService.rejectBookingRequest(bookingId);
      debugPrint("✓ Booking service success");

      final ride = await _fetchRide(bookingData['rideId'] ?? '');
      final passengerName = await _fetchUserName(passengerId);

      // → Calling updated rich contextual NotificationService
      debugPrint("→ Calling NotificationService.sendNotification()");
      await NotificationService.sendNotification(
        receiverId: passengerId,
        type: 'booking_declined',
        passengerName: passengerName,
        driverName: ride?.driverName ?? 'Driver',
        origin: bookingData['leavingFrom'] ?? '',
        destination: bookingData['goingTo'] ?? '',
        seatsCount: bookingData['seatsBooked'] ?? 1,
      );
      debugPrint(
        "✓ Contextual decline notification sent to passenger: $passengerId",
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking declined & passenger notified.')),
      );
    } catch (e) {
      debugPrint("✗ EXCEPTION: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

// 1. Add this method inside your _ActivityScreenState class code block
void _handlePassengerCancellation(BuildContext context, String bookingId) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.primary, size: 22),
          SizedBox(width: 8),
          Text(
            'Policy Notice', 
            style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
      content: const Text(
        'To maintain platform reliability and prevent last-minute driver strandings, bookings cannot be automatedly canceled within 2 hours of departure. \n\nPlease coordinate directly with your driver for manual adjustment.',
        style: TextStyle(color: AppColors.textDarkSoft, fontSize: 14, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'UNDERSTOOD', 
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
        ),
      ],
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Your Activity',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            const NotificationBadgeIcon(iconColor: Colors.white),
            const SizedBox(width: 10), // Clean spacing padding
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textDarkMuted,
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
            tabs: [
              Tab(text: 'AS PASSENGER'),
              Tab(text: 'AS DRIVER'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildPassengerActivityView(), _buildDriverActivityView()],
        ),
      ),
    );
  }

  Widget _buildPassengerActivityView() {
    return StreamBuilder<List<BookingModel>>(
      stream: _passengerBookingsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppLoader();
        }

        if (snapshot.hasError) {
          return _buildEmptyState(
            icon: Icons.error_outline,
            title: 'Could not load bookings.',
          );
        }

        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) {
          return _buildEmptyState(
            icon: Icons.event_seat,
            title: 'No passenger activity yet.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: bookings.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final booking = bookings[index];

            return FutureBuilder<RideModel?>(
              future: _fetchRide(booking.rideId),
              builder: (context, rideSnapshot) {
                final ride = rideSnapshot.data;
                final status = _displayStatus(booking.status);

                return PassengerBookingCard(
                  origin: booking.leavingFrom,
                  destination: booking.goingTo,
                  timeText: ride == null
                      ? 'Ride time not available'
                      : _rideTimeText(ride),
                  status: status,
                  driverName: ride?.driverName ?? 'Driver',
                  detailsText: _bookingDetailsText(booking),
                  statusColor: _statusColor(booking.status),
                  onChatPressed: () async {
                  
                    final User? currentUser = FirebaseAuth.instance.currentUser;
                    if (currentUser == null) return;

                    final String currentUserName =
                        await _fetchUserName(currentUser.uid);

                    if (!mounted) return;

                    _navigateToConversation(
                      bookingId: booking.bookingId,
                      driverId: booking.driverId,
                      passengerId: booking.passengerId,
                      driverName: ride?.driverName ?? 'Driver',
                      passengerName: currentUserName,
                    );
                  },
                  onCancelPressed: () => _handlePassengerCancellation(context, booking.bookingId),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDriverActivityView() {
    return StreamBuilder<List<RideModel>>(
      stream: _driverRidesStream(),
      builder: (context, rideSnapshot) {
        if (rideSnapshot.connectionState == ConnectionState.waiting) {
          return const AppLoader();
        }

        if (rideSnapshot.hasError) {
          return _buildEmptyState(
            icon: Icons.error_outline,
            title: 'Could not load your rides.',
          );
        }

        final rides = rideSnapshot.data ?? [];
        if (rides.isEmpty) {
          return _buildEmptyState(
            icon: Icons.directions_car,
            title: 'No driver activity yet.',
          );
        }

        return StreamBuilder<List<BookingModel>>(
          stream: _driverBookingsStream(),
          builder: (context, bookingSnapshot) {
            if (bookingSnapshot.connectionState == ConnectionState.waiting) {
              return const AppLoader();
            }

            if (bookingSnapshot.hasError) {
              return _buildEmptyState(
                icon: Icons.error_outline,
                title: 'Could not load requests.',
              );
            }

            final bookings = bookingSnapshot.data ?? [];
            final sortedRides = [...rides];

            sortedRides.sort((a, b) {
              final bTime = _latestDriverActivityTime(b, bookings);
              final aTime = _latestDriverActivityTime(a, bookings);
              return bTime.compareTo(aTime);
            });

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: sortedRides.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ride = sortedRides[index];
                final activeBookings = bookings.where((booking) {
                  return booking.rideId == ride.rideId &&
                      booking.status.toLowerCase() != 'declined';
                }).toList();

                activeBookings.sort((a, b) {
                  return _bookingTime(b).compareTo(_bookingTime(a));
                });

                return DriverRideCard(
                  origin: ride.leavingFrom,
                  destination: ride.goingTo,
                  timeText: _rideTimeText(ride),
                  totalSeats: ride.seatsOffered,
                  ride: ride,
                  seatsRemaining: ride.seatsRemaining,
                  requestList: activeBookings.map((booking) {
                    return _buildDriverRequestTile(booking, ride);
                  }).toList(),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildDriverRequestTile(BookingModel booking, RideModel ride) {
    return FutureBuilder<String>(
      future: _fetchUserName(booking.passengerId),
      builder: (context, snapshot) {
        final passengerName = snapshot.data ?? 'Passenger';
        final seatWord = booking.seatsBooked == 1 ? 'seat' : 'seats';

        return PassengerRequestTile(
          passengerName: passengerName,
          seatsRequested: '${booking.seatsBooked} $seatWord',
          status: booking.status,
          ride: ride,
          onAccept: () {
            _acceptBooking(booking);
          },
          onReject: () {
            _rejectBooking(booking.bookingId, booking.passengerId);
          },
          onChat: () {
            _navigateToConversation(
              bookingId: booking.bookingId,
              driverId: booking.driverId,
              passengerId: booking.passengerId,
              driverName: ride.driverName.isEmpty ? 'Driver' : ride.driverName,
              passengerName: passengerName,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.surfaceDark,
              child: Icon(icon, color: AppColors.textDarkMuted, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textDarkMuted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
