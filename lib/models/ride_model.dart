import 'package:cloud_firestore/cloud_firestore.dart';

class RideModel {
  final String driverId;
  final String driverName;
  final String vehicleId;
  final String leavingFrom;
  final List<String> stopovers;
  final String goingTo;
  final String date;
  final String time;
  final double pricePerPassenger;
  final int seatsAvailable;
  final String notes;
  final Timestamp departureTime;
  final Timestamp? createdAt;

  RideModel({
    required this.driverId,
    required this.driverName,
    required this.vehicleId,
    required this.leavingFrom,
    required this.stopovers,
    required this.goingTo,
    required this.date,
    required this.time,
    required this.pricePerPassenger,
    required this.seatsAvailable,
    required this.notes,
    required this.departureTime,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'driverId': driverId,
      'driverName': driverName,
      'vehicleId': vehicleId,
      'leavingFrom': leavingFrom,
      'stopovers': stopovers,
      'goingTo': goingTo,
      'date': date,
      'time': time,
      'pricePerPassenger': pricePerPassenger,
      'seatsAvailable': seatsAvailable,
      'notes': notes,
      'departureTime': departureTime,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  factory RideModel.fromMap(Map<String, dynamic> map) {
    return RideModel(
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      vehicleId: map['vehicleId'] ?? '',
      leavingFrom: map['leavingFrom'] ?? '',
      stopovers: List<String>.from(map['stopovers'] ?? const []),
      goingTo: map['goingTo'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      pricePerPassenger: (map['pricePerPassenger'] ?? 0).toDouble(),
      seatsAvailable: map['seatsAvailable'] ?? 1,
      notes: map['notes'] ?? '',
      departureTime: map['departureTime'] as Timestamp,
      createdAt: map['createdAt'] as Timestamp?,
    );
  }
}
