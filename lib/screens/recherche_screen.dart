import 'dart:async';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/user_service.dart';
import 'profile_screen.dart';

class RechercheScreen extends StatefulWidget {
  const RechercheScreen({super.key});

  @override
  State<RechercheScreen> createState() => _RechercheScreenState();
}

class _RechercheScreenState extends State<RechercheScreen> {
  final _controller = TextEditingController();
  final _userService = UserService();
  Timer? _attente;
  List<AppUser> _resultats = [];
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _attente?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _quandTexteChange(String texte) {
    _attente?.cancel();
    _attente = Timer(const Duration(milliseconds: 400), () => _chercher(texte));
  }

  Future<void> _chercher(String texte) async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    try {
      final res = await _userService.rechercher(texte);
      if (!mounted) return;
      setState(() => _resultats = res);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erreur = 'Erreur de recherche');
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher des membres')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: _quandTexteChange,
              decoration: const InputDecoration(
                hintText: 'Nom du membre',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _contenu()),
        ],
      ),
    );
  }

  Widget _contenu() {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_erreur != null) {
      return Center(child: Text(_erreur!));
    }
    if (_controller.text.trim().isEmpty) {
      return const Center(child: Text('Tapez un nom pour rechercher'));
    }
    if (_resultats.isEmpty) {
      return const Center(child: Text('Aucun membre trouvé'));
    }
    return ListView.builder(
      itemCount: _resultats.length,
      itemBuilder: (context, i) {
        final u = _resultats[i];
        return ListTile(
          leading: CircleAvatar(
            child: Text(u.nom.isNotEmpty ? u.nom[0].toUpperCase() : '?'),
          ),
          title: Text(u.nom),
          subtitle: u.bio.isEmpty ? null : Text(u.bio, maxLines: 1),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProfileScreen(uid: u.uid)),
          ),
        );
      },
    );
  }
}