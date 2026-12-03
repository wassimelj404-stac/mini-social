import 'package:flutter/material.dart';
import '../models/app_user.dart';
import 'recherche_screen.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatelessWidget {
  final String uid;
  const ProfileScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final userService = UserService();
    final estMoi = uid == userService.currentUid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          if (estMoi) ...[
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Rechercher',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RechercheScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Paramètres',
              onPressed: () => Navigator.pushNamed(context, '/parametres'),
            ),
          ],
        ],
      ),
      body: StreamBuilder<AppUser?>(
        stream: userService.userStream(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(child: Text('Erreur de chargement du profil'));
          }
          final user = snap.data;
          if (user == null) {
            return const Center(child: Text('Profil introuvable'));
          }
          final initiale =
          user.nom.isNotEmpty ? user.nom[0].toUpperCase() : '?';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 50,
                  child: Text(initiale, style: const TextStyle(fontSize: 36)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user.nom,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                user.bio.isEmpty ? 'Aucune biographie' : user.bio,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                '${user.nbAmis} ami(s)',
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}