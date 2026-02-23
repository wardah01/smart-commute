class UserModel {
  final String uid;
  final String firstName;
   final String lastName;
  final String email;
  final String phoneNumber;
  final String? licensePlate; 
  final String profession;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.licensePlate,
    required this.profession,
  });

  //Object to map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
        'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'licensePlate': licensePlate,
      'profession' : profession,
    };
  }

  //Map to object
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      firstName: map['firstName'] ?? '',
        lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      licensePlate: map['licensePlate'], // Can stay null
      profession: map['profession']?? '',
    );
  }
}