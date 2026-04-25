import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/participate.model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ParticipateUtils {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static final _collection = _db.collection('participations');

  // Participer à un évènement
  static Future<void> participate(String eventId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Vous devez être connecté.');

      // Vérifie si l'user participe déjà
      final already = await isParticipating(eventId);
      if (already) throw Exception('Vous participez déjà à cet événement.');

      final participation = ParticipateModel(
        id: '',
        userId: user.uid,
        eventId: eventId,
      );

      await _collection.add(participation.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

  // Quitter un évènement
  static Future<void> cancelParticipation(String eventId) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw Exception('Vous devez être connecté.');

      // Trouve le document de participation
      final query = await _collection
          .where('userId', isEqualTo: uid)
          .where('eventId', isEqualTo: eventId)
          .get();

      if (query.docs.isEmpty) throw Exception('Participation introuvable.');

      // Supprime le document
      await query.docs.first.reference.delete();
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

  // s'il participe déjà  à cet evènement
  static Future<bool> isParticipating(String eventId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    final query = await _collection
        .where('userId', isEqualTo: uid)
        .where('eventId', isEqualTo: eventId)
        .get();

    return query.docs.isNotEmpty;
  }

  // Lister les participants d'un évènement
  static Stream<List<ParticipateModel>> listParticipants(String eventId) {
    return _collection
        .where('eventId', isEqualTo: eventId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ParticipateModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Lister tous les évènements du user
  static Stream<List<ParticipateModel>> listMyParticipations() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _collection
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ParticipateModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
