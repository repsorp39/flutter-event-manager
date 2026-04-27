import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventUtils {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static final _collection = _db.collection('events');

  //Créer un évènement
  static Future<void> createEvent({
    required String title,
    required DateTime eventDate,
    required String description,
    required String imageUrl,
  }) async {
    try {
      // Vérifie qu'un utilisateur est connecté
      final user = _auth.currentUser;
      if (user == null) throw Exception('Vous devez être connecté.');

      final event = EventModel(
        id: '',
        authorId: user.uid,
        title: title,
        description: description,
        imageUrl: imageUrl,
        eventDate: eventDate,
      );

      await _collection.add(event.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue : $e');
    }
  }

  // Lister tous les évènements
  static Stream<List<EventModel>> listEvents() {
    return _collection
        .orderBy('eventDate') // le plus récent d'abord
        .snapshots() // on écoute en temps réel sur la collection
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => EventModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  static bool onLive(EventModel event) {
    final now = DateTime.now();
    bool isToday =
        event.eventDate.year == now.year &&
        event.eventDate.month == now.month &&
        event.eventDate.day == now.day;
    return isToday;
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
