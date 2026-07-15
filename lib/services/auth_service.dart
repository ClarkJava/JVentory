import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  
  
  Future<UserModel> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) {
      await _auth.signOut();
      throw Exception('User profile not found. Contact your administrator.');
    }
    final user = UserModel.fromDoc(doc);
    if (user.status == UserStatus.inactive) {
      await _auth.signOut();
      throw Exception('Account is inactive. Contact your administrator.');
    }
    return user;
  }

  
  Future<void> signOut() => _auth.signOut();

  
  Future<UserModel?> fetchUserModel(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }
}
