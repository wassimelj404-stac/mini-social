import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  final _picker = ImagePicker();
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<XFile>> choisirGalerie() async {
    final fichiers = await _picker.pickMultiImage(limit: 4);
    return fichiers.take(4).toList();
  }

  Future<XFile?> prendrePhoto() =>
      _picker.pickImage(source: ImageSource.camera);

  /// Compresse puis envoie les photos, retourne les URLs publiques.
  Future<List<String>> envoyerPhotos(List<XFile> fichiers) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final urls = <String>[];
    for (var i = 0; i < fichiers.length; i++) {
      final bytes = await FlutterImageCompress.compressWithFile(
        fichiers[i].path,
        minWidth: 1080,
        minHeight: 1080,
        quality: 70,
        format: CompressFormat.jpeg,
      );
      if (bytes == null) throw Exception('Compression impossible');
      final chemin = '$uid/${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      await _client.storage.from('photos').uploadBinary(
        chemin,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );
      urls.add(_client.storage.from('photos').getPublicUrl(chemin));
    }
    return urls;
  }
}