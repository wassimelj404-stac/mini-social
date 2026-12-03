import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/ami_service.dart';
import '../services/user_service.dart';
import 'amis_screen.dart';
import 'nouvelle_publication_screen.dart';
import 'recherche_screen.dart';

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
              icon: const Icon(Icons.edit),
              tooltip: 'Publier',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const NouvellePublicationScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.people),
              tooltip: 'Amis et demandes',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AmisScreen()),
              ),
            ),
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
              if (!estMoi) ...[
                const SizedBox(height: 24),
                _BoutonRelation(autreUid: uid),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BoutonRelation extends StatefulWidget {
  final String autreUid;
  const _BoutonRelation({required this.autreUid});

  @override
  State<_BoutonRelation> createState() => _BoutonRelationState();
}

class _BoutonRelationState extends State<_BoutonRelation> {
  final _service = AmiService();
  late final Stream<Relation> _flux;
  bool _occupe = false;

  @override
  void initState() {
    super.initState();
    _flux = _service.relationAvec(widget.autreUid);
  }

  Future<void> _executer(Future<void> Function() action) async {
    setState(() => _occupe = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _confirmerRetrait() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retirer cet ami ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Non')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Oui')),
        ],
      ),
    );
    if (ok == true) await _executer(() => _service.retirerAmi(widget.autreUid));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Relation>(
      stream: _flux,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Text('Erreur', textAlign: TextAlign.center);
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final autre = widget.autreUid;

        switch (snap.data!) {
          case Relation.aucune:
            return FilledButton.icon(
              onPressed: _occupe
                  ? null
                  : () => _executer(() => _service.envoyerDemande(autre)),
              icon: const Icon(Icons.person_add),
              label: const Text('Ajouter'),
            );
          case Relation.demandeEnvoyee:
            return OutlinedButton.icon(
              onPressed: _occupe
                  ? null
                  : () => _executer(() => _service.annulerDemande(autre)),
              icon: const Icon(Icons.hourglass_top),
              label: const Text('Demande envoyée (annuler)'),
            );
          case Relation.demandeRecue:
            return Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _occupe
                        ? null
                        : () => _executer(() => _service.accepterDemande(autre)),
                    child: const Text('Accepter'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _occupe
                        ? null
                        : () => _executer(() => _service.refuserDemande(autre)),
                    child: const Text('Refuser'),
                  ),
                ),
              ],
            );
          case Relation.amis:
            return OutlinedButton.icon(
              onPressed: _occupe ? null : _confirmerRetrait,
              icon: const Icon(Icons.check),
              label: const Text('Amis'),
            );
        }
      },
    );
  }
}