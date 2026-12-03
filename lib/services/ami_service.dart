import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum Relation { aucune, demandeEnvoyee, demandeRecue, amis }

class AmiService {
  final _db = FirebaseFirestore.instance;

  String get moi => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> _demande(String de, String a) =>
      _db.collection('demandes').doc('${de}_$a');

  DocumentReference<Map<String, dynamic>> _ami(String uid, String aid) =>
      _db.collection('users').doc(uid).collection('amis').doc(aid);

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  // L'état de la relation avec un autre membre, en temps réel
  Stream<Relation> relationAvec(String autre) {
    late StreamController<Relation> controller;
    final subs = <StreamSubscription>[];
    bool? estAmi, envoyee, recue;

    void publier() {
      if (estAmi == null || envoyee == null || recue == null) return;
      if (estAmi!) {
        controller.add(Relation.amis);
      } else if (envoyee!) {
        controller.add(Relation.demandeEnvoyee);
      } else if (recue!) {
        controller.add(Relation.demandeRecue);
      } else {
        controller.add(Relation.aucune);
      }
    }

    controller = StreamController<Relation>(
      onListen: () {
        subs.add(_ami(moi, autre).snapshots().listen((d) {
          estAmi = d.exists;
          publier();
        }, onError: controller.addError));
        subs.add(_demande(moi, autre).snapshots().listen((d) {
          envoyee = d.exists;
          publier();
        }, onError: controller.addError));
        subs.add(_demande(autre, moi).snapshots().listen((d) {
          recue = d.exists;
          publier();
        }, onError: controller.addError));
      },
      onCancel: () {
        for (final s in subs) {
          s.cancel();
        }
      },
    );
    return controller.stream;
  }

  Future<void> envoyerDemande(String autre) {
    return _demande(moi, autre).set({
      'de': moi,
      'a': autre,
      'statut': 'en_attente',
      'creeLe': FieldValue.serverTimestamp(),
    });
  }

  Future<void> annulerDemande(String autre) => _demande(moi, autre).delete();

  Future<void> refuserDemande(String de) => _demande(de, moi).delete();

  Future<void> accepterDemande(String de) {
    final batch = _db.batch();
    final maintenant = FieldValue.serverTimestamp();
    batch.delete(_demande(de, moi));
    batch.set(_ami(moi, de), {'depuis': maintenant});
    batch.set(_ami(de, moi), {'depuis': maintenant});
    batch.update(_user(moi), {'nbAmis': FieldValue.increment(1)});
    batch.update(_user(de), {'nbAmis': FieldValue.increment(1)});
    return batch.commit();
  }

  Future<void> retirerAmi(String aid) {
    final batch = _db.batch();
    batch.delete(_ami(moi, aid));
    batch.delete(_ami(aid, moi));
    batch.update(_user(moi), {'nbAmis': FieldValue.increment(-1)});
    batch.update(_user(aid), {'nbAmis': FieldValue.increment(-1)});
    return batch.commit();
  }

  // Pour l'écran « Amis et demandes »
  Stream<List<String>> mesAmis() => _db
      .collection('users')
      .doc(moi)
      .collection('amis')
      .snapshots()
      .map((s) => s.docs.map((d) => d.id).toList());

  Stream<List<String>> demandesRecues() => _db
      .collection('demandes')
      .where('a', isEqualTo: moi)
      .snapshots()
      .map((s) => s.docs.map((d) => d['de'] as String).toList());

  Stream<List<String>> demandesEnvoyees() => _db
      .collection('demandes')
      .where('de', isEqualTo: moi)
      .snapshots()
      .map((s) => s.docs.map((d) => d['a'] as String).toList());
}