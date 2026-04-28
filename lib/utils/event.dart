import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/event.model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventUtils {
  static final _db = FirebaseFirestore.instance;
  static final _collection = _db.collection('events');
  static final _auth = FirebaseAuth.instance;

  static Future<void> createEvent({
    required String title,
    required String description,
    required String eventDate,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Vous devez être connecté.');

      final event = EventModel(
        id: '',
        title: title,
        description: description,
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

  static Stream<List<EventModel>> listEvents() {
    return _collection
        .orderBy('eventDate')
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

  // Nouvelle fonction qui retourne les événements avec les infos de l'auteur et des participants
  static Stream<List<Map<String, dynamic>>> listEventsWithDetails() {
    return _collection.orderBy('eventDate').snapshots().asyncMap((
      snapshot,
    ) async {
      List<Map<String, dynamic>> eventsWithDetails = [];

      for (var doc in snapshot.docs) {
        final eventData = doc.data();
        final eventId = doc.id;

        // Récupérer les infos de l'auteur
        final authorId = eventData['authorId'];
        DocumentSnapshot authorDoc = await _db
            .collection('users')
            .doc(authorId)
            .get();
        final authorData = authorDoc.data() as Map<String, dynamic>;

        // Récupérer la liste des participants
        final participantsQuery = await _db
            .collection('participations')
            .where('eventId', isEqualTo: eventId)
            .get();

        List<String> participantsIds = [];
        for (var partDoc in participantsQuery.docs) {
          participantsIds.add(partDoc.data()['userId']);
        }

        // Formater comme dans le mock
        eventsWithDetails.add({
          'id': eventId,
          'author': {
            'name': authorData['lastname'] ?? '',
            'email': authorData['email'] ?? '',
            'firstname': authorData['firstname'] ?? '',
          },
          'title': eventData['title'] ?? '',
          'description': eventData['description'] ?? '',
          'eventDate': eventData['eventDate'] ?? '',
          'participants': participantsIds,
        });
      }

      return eventsWithDetails;
    });
  }
}
