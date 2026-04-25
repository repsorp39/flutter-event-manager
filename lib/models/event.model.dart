class EventModel {
  final String id;
  final String authorId;
  final String title;
  final String eventDate;

  EventModel({
    required this.id,
    required this.authorId,
    required this.title,
    required this.eventDate,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> map) => EventModel(
    id: id,
    authorId: map["authorId"] ?? '',
    title: map["title"] ?? '',
    eventDate: map["eventDate"] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'eventDate': eventDate,
    'title': title,
  };
}
