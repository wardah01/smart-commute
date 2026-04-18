import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_commute/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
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

  
  Future<User?> signUp(
    String firstName,
    String lastName,
    String email,
    String password,
    String phone,
    String profession,
    String? gender, {
    File? profileImageFile,
  }) async {
    try {
      final result = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 20));
      User? user = result.user;

      if (user != null) {
        String? profileImageUrl;
        try {
          profileImageUrl = await _uploadProfileImage(
            userId: user.uid,
            profileImageFile: profileImageFile,
          );
        } on FirebaseException catch (e) {
          // Do not fail the whole signup when only image upload fails.
          debugPrint('Profile image upload failed: ${e.message}');
        } on TimeoutException {
          debugPrint('Profile image upload timed out. Continuing signup.');
        }

        UserModel newUser = UserModel(
          uid: user.uid,
          firstName: firstName,
          lastName: lastName,
          email: email,
          phoneNumber: phone,
          profession: profession,
          gender: gender ?? '',
          profileImageUrl: profileImageUrl,
        );

        await _db
            .collection('users')
            .doc(user.uid)
            .set(newUser.toMap())
            .timeout(const Duration(seconds: 20));
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Signup failed. Please try again.';
    } on FirebaseException catch (e) {
      throw e.message ?? 'Saving user data failed. Please try again.';
    } on TimeoutException {
      throw 'Request timed out. Check your internet and try again.';
    } catch (e) {
      throw 'Signup failed: $e';
    }
  }

 
  Future<void> signOut() async {
    await _auth.signOut();
  }


  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> _uploadProfileImage({
    required String userId,
    File? profileImageFile,
  }) async {
    if (profileImageFile == null) {
      return null;
    }

    final imageRef = _storage
        .ref()
        .child('profile_images/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg');

    final snapshot = await imageRef
      .putFile(profileImageFile)
      .timeout(const Duration(seconds: 20));
    return snapshot.ref.getDownloadURL();
  }
  String? getCurrentUserId() {
  return FirebaseAuth.instance.currentUser?.uid;
}
}