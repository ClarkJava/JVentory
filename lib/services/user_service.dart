import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('users');

  
  Stream<List<UserModel>> getUsers() {
    return _col.orderBy('name').snapshots().map(
      (snap) => snap.docs.map((d) => UserModel.fromDoc(d)).toList(),
    );
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }

  
  
  
  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    
    FirebaseApp? secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'secondary_${DateTime.now().millisecondsSinceEpoch}',
        options: DefaultFirebaseOptions.currentPlatform,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = cred.user!.uid;

      
      await secondaryAuth.signOut();

      
      await _col.doc(uid).set(UserModel(
        id: uid,
        name: name,
        email: email.trim(),
        role: role,
        status: UserStatus.active,
      ).toMap());
    } finally {
      
      await secondaryApp?.delete();
    }
  }

  
  Future<void> updateUser(UserModel user) async {
    await _col.doc(user.id).update({
      'name': user.name,
      'role': user.role.name,
      'status': user.status.name,
    });
  }

  
  Future<void> setUserStatus(String uid, UserStatus status) async {
    await _col.doc(uid).update({'status': status.name});
  }
}
