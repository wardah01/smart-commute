import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_commute/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
final FirebaseMessaging _messaging = FirebaseMessaging.instance;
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
  String profileImageUrl = '';

  
  if (profileImageFile != null) {
    profileImageUrl = profileImageFile.path; 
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

  Future<void> updateFCMTokenInFirestore() async {
    try {
    
      String? uid = _auth.currentUser?.uid;
      
      if (uid == null) {
        print("🔊 [AuthService]: No user authenticated. Skipping token update.");
        return;
      }

      String? token = await _messaging.getToken();
      
      if (token != null) {
        await _db.collection('users').doc(uid).set(
          {'fcmToken': token},
          SetOptions(merge: true),
        );
        print("🔊 [AuthService]: FCM Token updated successfully.");
      } else {
        print("❌ [AuthService]: Firebase Messaging returned a null token.");
      }
    } catch (e) {
      print("❌ [AuthService] Failed to update FCM token: $e");
    }
  }
  Future<void> signOut() async {
    await _auth.signOut();
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  

  String? getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }
}
