import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/user.model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthUtils {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  // Register a new user
  static Future<UserModel?> register({
    required String email,
    required String password,
    required String firstname,
    required String lastname,
    required String gender,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = UserModel(
      id: cred.user?.uid,
      email: email,
      firstname: firstname,
      gender: gender,
      lastname: lastname,
    );
    await _db.collection('users').doc(user.id).set(user.toMap());
    return user;
  }

  static Future<UserModel?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final doc = await _db.collection('users').doc(cred.user!.uid).get();

      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      return null;
    }
  }

  // Logout
  static Future<void> logout() => _auth.signOut();

  // Get current user
  static User? get currentUser => _auth.currentUser;
}
