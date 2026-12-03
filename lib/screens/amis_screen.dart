import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/ami_service.dart';
import 'profile_screen.dart';

class AmisScreen extends StatelessWidget {
  const AmisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AmiService();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Amis et demandes'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Amis'),
              Tab(text: 'Reçues'),
              Tab(text: 'Envoyées'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ListeUtilisateurs(
              flux: service.mesAmis(),
              vide: 'Vous n\'avez pas encore d\'amis.',
              actionsBuilder: (uid) => [
                IconButton(
                  tooltip: 'Retirer',
                  icon: const Icon(Icons.person_remove),
                  onPressed: () => _confirmerRetrait(context, service, uid),
                ),
              ],
            ),
            _ListeUtilisateurs(
              flux: service.demandesRecues(),
              vide: 'Aucune demande reçue.',
              actionsBuilder: (uid) => [
                IconButton(
                  tooltip: 'Accepter',
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () =>
                      _executer(context, () => service.accepterDemande(uid)),
                ),
                IconButton(
                  tooltip: 'Refuser',
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  onPressed: () =>
                      _executer(context, () => service.refuserDemande(uid)),
                ),
              ],
            ),
            _ListeUtilisateurs(
              flux: service.demandesEnvoyees(),
              vide: 'Aucune demande envoyée.',
              actionsBuilder: (uid) => [
                TextButton(
                  onPressed: () =>
                      _executer(context, () => service.annulerDemande(uid)),
                  child: const Text('Annuler'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _executer(
      BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    }
  }

  static Future<void> _confirmerRetrait(
      BuildContext context, AmiService service, String uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retirer cet ami ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Oui'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _executer(context, () => service.retirerAmi(uid));
    }
  }
}

class _ListeUtilisateurs extends StatelessWidget {
  final Stream<List<String>> flux;
  final String vide;
  final List<Widget> Function(String uid) actionsBuilder;

  const _ListeUtilisateurs({
    required this.flux,
    required this.vide,
    required this.actionsBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: flux,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Erreur : ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final ids = snap.data!;
        if (ids.isEmpty) return Center(child: Text(vide));

        return ListView.separated(
          itemCount: ids.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) => _LigneUtilisateur(
            uid: ids[i],
            actions: actionsBuilder(ids[i]),
          ),
        );
      },
    );
  }
}

class _LigneUtilisateur extends StatelessWidget {
  final String uid;
  final List<Widget> actions;

  const _LigneUtilisateur({required this.uid, required this.actions});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream:
      FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        final data = snap.data?.data();
        final nom = (data?['nom'] as String?) ?? '...';
        final photo = (data?['photoUrl'] as String?) ?? '';

        return ListTile(
          leading: CircleAvatar(
            backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
            child: photo.isEmpty
                ? Text(nom.isNotEmpty ? nom[0].toUpperCase() : '?')
                : null,
          ),
          title: Text(nom),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: actions),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProfileScreen(uid: uid)),
          ),
        );
      },
    );
  }
}