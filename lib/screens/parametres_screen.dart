import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

class ParametresScreen extends StatefulWidget {
  const ParametresScreen({super.key});

  @override
  State<ParametresScreen> createState() => _ParametresScreenState();
}

class _ParametresScreenState extends State<ParametresScreen> {
  final _formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final bioController = TextEditingController();
  final _userService = UserService();
  bool _chargement = true;
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    final user = await _userService.userStream(_userService.currentUid).first;
    if (!mounted) return;
    setState(() {
      nomController.text = user?.nom ?? '';
      bioController.text = user?.bio ?? '';
      _chargement = false;
    });
  }

  @override
  void dispose() {
    nomController.dispose();
    bioController.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enregistrement = true);
    try {
      await _userService.updateProfile(
        nom: nomController.text.trim(),
        bio: bioController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) setState(() => _enregistrement = false);
    }
  }

  Future<void> _deconnexion() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Entrez votre nom (2 caractères minimum)'
                  : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: bioController,
              maxLength: 150,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Biographie',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _enregistrement ? null : _enregistrer,
              child: _enregistrement
                  ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Enregistrer'),
            ),
            const SizedBox(height: 40),
            OutlinedButton.icon(
              onPressed: _deconnexion,
              icon: const Icon(Icons.logout),
              label: const Text('Déconnexion'),
            ),
          ],
        ),
      ),
    );
  }
}