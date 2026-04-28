import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventUtils {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static final _collection = _db.collection('events');

  static Future<void> createEvent({
    required String title,
    required String description,
    required String eventDate,
  }) async {
    try {
      final user = _auth.currentUser;
      // On remet la vraie vérification : le user ДОIT être connecté
      if (user == null) throw Exception('Vous devez être connecté.');

      final event = EventModel(
        id: '', // Firebase va générer l'ID
        authorId: user.uid,
        title: title,
        description: description,
        eventDate: eventDate,
      );

      // _collection.add() va créer un nouveau document dans la collection "events"
      await _collection.add(event.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue : $e');
    }
  }

  static Stream<List<EventModel>> listEvents() {
    return _collection
        .orderBy('eventDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => EventModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static Stream<List<EventModel>> listMyEvents() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _collection
        .where('authorId', isEqualTo: uid)
        .orderBy('eventDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => EventModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
