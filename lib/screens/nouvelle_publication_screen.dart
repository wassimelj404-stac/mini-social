import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/post.dart';
import '../services/post_service.dart';
import '../services/storage_service.dart';

class NouvellePublicationScreen extends StatefulWidget {
  const NouvellePublicationScreen({super.key});

  @override
  State<NouvellePublicationScreen> createState() =>
      _NouvellePublicationScreenState();
}

class _NouvellePublicationScreenState extends State<NouvellePublicationScreen> {
  final _texteCtrl = TextEditingController();
  final _service = PostService();
  final _storage = StorageService();
  final List<XFile> _photos = [];
  Visibilite _visibilite = Visibilite.amis;
  bool _envoi = false;

  @override
  void dispose() {
    _texteCtrl.dispose();
    super.dispose();
  }

  void _message(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _galerie() async {
    final choisies = await _storage.choisirGalerie();
    if (choisies.isEmpty) return;
    setState(() {
      for (final f in choisies) {
        if (_photos.length < 4) _photos.add(f);
      }
    });
  }

  Future<void> _camera() async {
    if (_photos.length >= 4) {
      _message('Maximum 4 photos.');
      return;
    }
    final f = await _storage.prendrePhoto();
    if (f != null) setState(() => _photos.add(f));
  }

  Future<void> _publier() async {
    final texte = _texteCtrl.text.trim();
    if (texte.isEmpty && _photos.isEmpty) {
      _message('Écrivez quelque chose ou ajoutez une photo.');
      return;
    }
    setState(() => _envoi = true);
    try {
      final urls =
      _photos.isEmpty ? <String>[] : await _storage.envoyerPhotos(_photos);
      await _service.creerPost(
        texte: texte,
        visibilite: _visibilite,
        photos: urls,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _message('Erreur : $e');
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle publication')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _texteCtrl,
            maxLines: 6,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Quoi de neuf ?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _envoi ? null : _galerie,
                icon: const Icon(Icons.photo_library),
                label: const Text('Galerie'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _envoi ? null : _camera,
                icon: const Icon(Icons.photo_camera),
                label: const Text('Appareil photo'),
              ),
            ],
          ),
          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_photos[i].path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () => setState(() => _photos.removeAt(i)),
                        child: const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.black54,
                          child: Icon(Icons.close,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SegmentedButton<Visibilite>(
            segments: const [
              ButtonSegment(
                value: Visibilite.amis,
                icon: Icon(Icons.people),
                label: Text('Amis'),
              ),
              ButtonSegment(
                value: Visibilite.publique,
                icon: Icon(Icons.public),
                label: Text('Public'),
              ),
            ],
            selected: {_visibilite},
            onSelectionChanged: (s) => setState(() => _visibilite = s.first),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _envoi ? null : _publier,
            child: _envoi
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Publier'),
          ),
        ],
      ),
    );
  }
}