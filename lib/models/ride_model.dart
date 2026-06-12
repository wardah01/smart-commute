import 'package:cloud_firestore/cloud_firestore.dart';

class RideModel {
  final String rideId;
  final String driverId;
  final String driverName;
  final String vehicleId;
  final String leavingFrom;
  final List<String> stopovers;
  final String goingTo;
  final String date;
  final String time;
  final double pricePerPassenger;
  final int seatsOffered;
  final int seatsRemaining;
  final List<String> bookedUserIds;
  final String rideStatus;
  final String notes;
  final Timestamp departureTime;
  final Timestamp? createdAt;

  RideModel({
    this.rideId = '',
    required this.driverId,
    required this.driverName,
    required this.vehicleId,
    required this.leavingFrom,
    required this.stopovers,
    required this.goingTo,
    required this.date,
    required this.time,
    required this.pricePerPassenger,
    required this.seatsOffered,
    required this.seatsRemaining,
    required this.bookedUserIds,
    required this.rideStatus,
    required this.notes,
    required this.departureTime,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'rideId': rideId,
      'driverId': driverId,
      'driverName': driverName,
      'vehicleId': vehicleId,
      'leavingFrom': leavingFrom.trim().toLowerCase(),
      'stopovers': stopovers,
      'goingTo': goingTo.trim().toLowerCase(),
      'date': date,
      'time': time,
      'pricePerPassenger': pricePerPassenger,
      'seatsOffered': seatsOffered,
      'seatsRemaining': seatsRemaining,
      'bookedUserIds': bookedUserIds,
      'rideStatus': rideStatus,
      'notes': notes,
      'departureTime': departureTime,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  factory RideModel.fromMap(Map<String, dynamic> map, String docId) {
    return RideModel(
      rideId: map['rideId'] ?? docId,
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      vehicleId: map['vehicleId'] ?? '',
      leavingFrom: map['leavingFrom'] ?? '',
      stopovers: List<String>.from(map['stopovers'] ?? const []),
      goingTo: map['goingTo'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      pricePerPassenger: (map['pricePerPassenger'] ?? 0).toDouble(),
      seatsOffered: map['seatsOffered'] ?? 0,
      seatsRemaining: map['seatsRemaining'] ?? 0,
      bookedUserIds: List<String>.from(map['bookedUserIds'] ?? const []),
      rideStatus: map['status'] ?? map['rideStatus'] ?? 'available',
      notes: map['notes'] ?? '',
      departureTime: map['departureTime'] as Timestamp,
      createdAt: map['createdAt'] as Timestamp?,
    );
  }
}
