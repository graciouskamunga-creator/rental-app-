import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user; // Current user
  User? get user => _user;

  AuthService() {
    // Listen to auth changes
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners(); // Notify UI whenever user changes
    });
  }

  // Register with email & password
  Future<User?> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email, 
      password: password,
    );
    User? user = cred.user;

    if (user != null) {
      await _db.collection("users").doc(user.uid).set({
        "name": name,
        "email": email,
        "createdAt": DateTime.now(),
        "role": "user", // default role
      });
      _user = user;
      notifyListeners();
    }

    return user;
  }

  // Login with email & password
  Future<User?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email, 
      password: password,
    );
    _user = cred.user;
    notifyListeners();
    return _user;
  }

  // Continue with Google
  Future<User?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCred = await _auth.signInWithCredential(credential);
    final user = userCred.user;

    if (user != null) {
      // Save user in Firestore if new
      final doc = _db.collection("users").doc(user.uid);
      if (!(await doc.get()).exists) {
        await doc.set({
          "name": user.displayName,
          "email": user.email,
          "createdAt": DateTime.now(),
          "role": "user",
        });
      }
      _user = user;
      notifyListeners();
    }

    return user;
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }
}
