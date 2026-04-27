class EventModel {
  final String id;
  final String authorId;
  final String title;
  final String description;
  final DateTime eventDate;
  final String imageUrl; 

  EventModel({
    required this.id,
    required this.authorId,
    required this.title,
    required this.description,
    required this.eventDate,
    required this.imageUrl,
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> map) => EventModel(
    id: id,
    authorId: map["authorId"] ?? '',
    title: map["title"] ?? '',
    description: map["description"] ?? '' ,
    imageUrl: map["imageUrl"] ?? '',
    eventDate: map["eventDate"] ,
  );

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'eventDate': eventDate,
    'title': title,
  };
}
