import 'package:cloud_firestore/cloud_firestore.dart';

class RideModel {
  final String driverId;
  final String leavingFrom;
  final List<String> stopovers;
  final String goingTo;
  final String date;
  final String time;
  final double pricePerPassenger;
  final int seatsAvailable;
  final String notes;
  final Timestamp? createdAt;

  RideModel({
    required this.driverId,
    required this.leavingFrom,
    required this.stopovers,
    required this.goingTo,
    required this.date,
    required this.time,
    required this.pricePerPassenger,
    required this.seatsAvailable,
    required this.notes,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'driverId': driverId,
      'leavingFrom': leavingFrom,
      'stopovers': stopovers,
      'goingTo': goingTo,
      'date': date,
      'time': time,
      'pricePerPassenger': pricePerPassenger,
      'seatsAvailable': seatsAvailable,
      'notes': notes,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  factory RideModel.fromMap(Map<String, dynamic> map) {
    return RideModel(
      driverId: map['driverId'] ?? '',
      leavingFrom: map['leavingFrom'] ?? '',
      stopovers: List<String>.from(map['stopovers'] ?? const []),
      goingTo: map['goingTo'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      pricePerPassenger: (map['pricePerPassenger'] ?? 0).toDouble(),
      seatsAvailable: map['seatsAvailable'] ?? 1,
      notes: map['notes'] ?? '',
      createdAt: map['createdAt'] as Timestamp?,
    );
  }
}
