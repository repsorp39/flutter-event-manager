class EventModel {
  final String id;
  final String authorId;
  final String title;
  final String description; // <-- Ajout de la description
  final String eventDate;

  EventModel({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.eventDate,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> map) => EventModel(
    id: id,
    authorId: map["authorId"] ?? '',
    title: map["title"] ?? '',
    description: map["description"] ?? '',
    eventDate: map["eventDate"] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'eventDate': eventDate,
    'title': title,
    'description': description,
  };
}
