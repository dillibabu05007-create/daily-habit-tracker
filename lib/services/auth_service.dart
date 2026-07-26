import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign Up
  Future<UserCredential> signUp(String email, String password, String name) async {
    try {
      // Set a timeout for Auth operation
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15));

      // Create user document in Firestore - using a timeout here as well
      if (credential.user != null) {
        UserModel newUser = UserModel(
          uid: credential.user!.uid,
          email: email,
          displayName: name,
          createdAt: DateTime.now(),
        );
        
        // We don't necessarily want to block the entire signup if Firestore write is slow, 
        // but we'll try it with a timeout.
        try {
          await _firestore
              .collection('users')
              .doc(credential.user!.uid)
              .set(newUser.toMap())
              .timeout(const Duration(seconds: 10));
        } catch (firestoreError) {
          debugPrint("Firestore write failed during signup: $firestoreError");
          // Continue anyway if Auth succeeded, or handle as needed
        }
      }
      
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<UserCredential> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      ).timeout(const Duration(seconds: 15));
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Password Reset
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
