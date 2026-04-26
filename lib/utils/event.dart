import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventUtils {
  static final _db = FirebaseFirestore.instance;
  static final _collection = _db.collection('events');
  static final _auth = FirebaseAuth.instance;

  // Créer un évènement
  static Future<void> createEvent({
    required String title,
    required String eventDate,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Vous devez être connecté.');

      final event = EventModel(
        id: '',
        title: title,
        eventDate: eventDate,
        authorId: user.uid,
      );

      await _collection.add(event.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

  // Récupérer un événement par son ID
  static Future<EventModel?> getEventById(String eventId) async {
    try {
      final doc = await _collection.doc(eventId).get();
      if (!doc.exists) return null;
      
      return EventModel.fromMap(doc.id, doc.data()!);
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

  // Stream pour écouter les changements d'un événement
  static Stream<EventModel?> getEventStream(String eventId) {
    return _collection
        .doc(eventId)
        .snapshots()
        .map((doc) => doc.exists 
            ? EventModel.fromMap(doc.id, doc.data()!)
            : null);
  }

  // Lister les évènements
  static Stream<List<EventModel>> listEvents() {
    return _collection
        .orderBy('eventDate', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => EventModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Lister mes évènements
  static Stream<List<EventModel>> listMyEvents() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _collection
        .where('authorId', isEqualTo: uid)
        .orderBy('eventDate', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => EventModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Créer un événement complet avec toutes les informations
  static Future<void> createFullEvent({
    required String title,
    required String eventDate,
    required String description,
    required String time,
    required String location,
    required String eventType,
    String imageUrl = '',
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Vous devez être connecté.');

      final event = EventModel(
        id: '',
        title: title,
        eventDate: eventDate,
        description: description,
        time: time,
        location: location,
        eventType: eventType,
        imageUrl: imageUrl,
        authorId: user.uid,
      );

      await _collection.add(event.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

}
