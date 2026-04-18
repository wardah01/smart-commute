class VehicleModel {
  final String? id;
  final String userId; 
  final String vehicleType; 
  final String model; 
  final String licensePlate;
  final String color;
  final int totalSeats; 

  VehicleModel({
    this.id,
    required this.userId,
    required this.vehicleType,
    required this.model,
    required this.licensePlate,
    required this.color,
    required this.totalSeats,
  });

  // For Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'vehicleType': vehicleType,
      'model': model,
      'licensePlate': licensePlate,
      'color': color,
      'totalSeats': totalSeats,
      'createdAt': DateTime.now(),
    };
  }

  
  factory VehicleModel.fromMap(Map<String, dynamic> map, String id) {
    return VehicleModel(
      id: id,
      userId: map['userId'] ?? '',
      vehicleType: map['vehicleType'] ?? '',
      model: map['model'] ?? '',
      licensePlate: map['licensePlate'] ?? '',
      color: map['color'] ?? '',
      totalSeats: map['totalSeats'] ?? 0,
    );
  }
}