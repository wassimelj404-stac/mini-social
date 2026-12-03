import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  Stream<AppUser?> userStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.id, doc.data()!);
    });
  }

  Future<void> updateProfile({required String nom, required String bio}) {
    return _db.collection('users').doc(currentUid).set({
      'nom': nom,
      'nomMinuscule': nom.toLowerCase(),
      'bio': bio,
    }, SetOptions(merge: true));
  }
}