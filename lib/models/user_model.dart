class UserModel {
  final String uid;
  final String firstName;
   final String lastName;
  final String email;
  final String phoneNumber;
  final String? licensePlate; 
  final String? profileImageUrl;
  final String profession;
  final String gender;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.licensePlate,
    this.profileImageUrl,
    required this.profession,
    required this.gender,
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
      'profileImageUrl': profileImageUrl,
      'profession' : profession,
      'gender': gender,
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
      profileImageUrl: map['profileImageUrl'],
      profession: map['profession']?? '',
      gender:  map['gender'] ?? '',
    );
  }
}