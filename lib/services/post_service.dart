import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post.dart';

class PostService {
  final _db = FirebaseFirestore.instance;

  String get moi => FirebaseAuth.instance.currentUser!.uid;

  Future<String> creerPost({
    required String texte,
    required Visibilite visibilite,
    List<String> photos = const [],
    StatutPost statut = StatutPost.publiee,
  }) async {
    final ref = _db.collection('posts').doc();
    await ref.set({
      'auteur': moi,
      'texte': texte,
      'photos': photos,
      'visibilite': visibilite == Visibilite.publique ? 'publique' : 'amis',
      'statut': Post.statutVersString(statut),
      'nbJaime': 0,
      'nbCommentaires': 0,
      'creeLe': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> modifierTexte(String postId, String texte) =>
      _db.collection('posts').doc(postId).update({'texte': texte});

  Future<void> supprimer(String postId) =>
      _db.collection('posts').doc(postId).delete();

  Stream<List<Post>> mesPosts() => _db
      .collection('posts')
      .where('auteur', isEqualTo: moi)
      .orderBy('creeLe', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Post.fromDoc).toList());
}