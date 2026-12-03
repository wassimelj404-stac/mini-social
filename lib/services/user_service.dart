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

  Future<List<AppUser>> rechercher(String texte) async {
    final q = texte.trim().toLowerCase();
    if (q.isEmpty) return [];
    final snap = await _db
        .collection('users')
        .orderBy('nomMinuscule')
        .startAt([q])
        .endAt(['$q\uf8ff'])
        .limit(20)
        .get();
    return snap.docs
        .map((d) => AppUser.fromMap(d.id, d.data()))
        .where((u) => u.uid != currentUid)
        .toList();
  }
}