import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_commute/models/user_model.dart';



class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "An error occurred";
    }
  }

  
  Future<User?> signUp(String firstName, String lastName, String email, String password, String phone, String profession, String? gender) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      User? user = result.user;

      if (user != null) {
        UserModel newUser = UserModel(
          uid: user.uid,
          firstName: firstName,
          lastName: lastName,
          email: email,
          phoneNumber: phone,
          profession: profession,
          gender: gender ?? '',
        );

        await _db.collection('users').doc(user.uid).set(newUser.toMap());
      }
      return user;
    } catch (e) {
      print("Signup Error: ${e.toString()}");
      return null;
    }
  }

 
  Future<void> signOut() async {
    await _auth.signOut();
  }


  Stream<User?> get authStateChanges => _auth.authStateChanges();
}