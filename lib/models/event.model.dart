class EventModel {
  final String id;
  final String authorId;
  final String title;
  final String eventDate;
  final String description;
  final String time;
  final String location;
  final String imageUrl;
  final String eventType;

  EventModel({
    required this.id,
    required this.authorId,
    required this.title,
    required this.eventDate,
    this.description = '',
    this.time = '',
    this.location = '',
    this.imageUrl = '',
    this.eventType = '',
  });

  factory EventModel.fromMap(String id, Map<String, dynamic> map) => EventModel(
    id: id,
    authorId: map["authorId"] ?? '',
    title: map["title"] ?? '',
    eventDate: map["eventDate"] ?? '',
    description: map["description"] ?? '',
    time: map["time"] ?? '',
    location: map["location"] ?? '',
    imageUrl: map["imageUrl"] ?? '',
    eventType: map["eventType"] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'authorId': authorId,
    'eventDate': eventDate,
    'title': title,
    'description': description,
    'time': time,
    'location': location,
    'imageUrl': imageUrl,
    'eventType': eventType,
  };
}
