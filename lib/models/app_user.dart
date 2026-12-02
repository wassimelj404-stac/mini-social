class AppUser {
  final String uid;
  final String nom;
  final String photoUrl;
  final String bio;
  final int nbAmis;

  AppUser({
    required this.uid,
    required this.nom,
    this.photoUrl = '',
    this.bio = '',
    this.nbAmis = 0,
  });

  Map<String, dynamic> toMap() => {
    'nom': nom,
    'nomMinuscule': nom.toLowerCase(),
    'photoUrl': photoUrl,
    'bio': bio,
    'nbAmis': nbAmis,
  };

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
    uid: uid,
    nom: m['nom'] ?? '',
    photoUrl: m['photoUrl'] ?? '',
    bio: m['bio'] ?? '',
    nbAmis: m['nbAmis'] ?? 0,
  );
}