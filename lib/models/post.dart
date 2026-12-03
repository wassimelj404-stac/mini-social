import 'package:cloud_firestore/cloud_firestore.dart';

enum Visibilite { amis, publique }

enum StatutPost { enAttente, publiee, refusee }

class Post {
  final String id;
  final String auteur;
  final String texte;
  final List<String> photos;
  final Visibilite visibilite;
  final StatutPost statut;
  final int nbJaime;
  final int nbCommentaires;
  final DateTime? creeLe;

  Post({
    required this.id,
    required this.auteur,
    required this.texte,
    this.photos = const [],
    this.visibilite = Visibilite.amis,
    this.statut = StatutPost.publiee,
    this.nbJaime = 0,
    this.nbCommentaires = 0,
    this.creeLe,
  });

  static String statutVersString(StatutPost s) {
    switch (s) {
      case StatutPost.enAttente:
        return 'en_attente';
      case StatutPost.publiee:
        return 'publiee';
      case StatutPost.refusee:
        return 'refusee';
    }
  }

  static StatutPost statutDepuisString(String? s) {
    switch (s) {
      case 'en_attente':
        return StatutPost.enAttente;
      case 'refusee':
        return StatutPost.refusee;
      default:
        return StatutPost.publiee;
    }
  }

  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Post(
      id: d.id,
      auteur: m['auteur'] ?? '',
      texte: m['texte'] ?? '',
      photos: List<String>.from(m['photos'] ?? const []),
      visibilite:
      m['visibilite'] == 'publique' ? Visibilite.publique : Visibilite.amis,
      statut: statutDepuisString(m['statut'] as String?),
      nbJaime: m['nbJaime'] ?? 0,
      nbCommentaires: m['nbCommentaires'] ?? 0,
      creeLe: (m['creeLe'] as Timestamp?)?.toDate(),
    );
  }
}