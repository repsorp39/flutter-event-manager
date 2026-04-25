class ParticipateModel {
  final String id;
  final String userId;
  final String eventId;

  ParticipateModel({
    required this.id,
    required this.userId,
    required this.eventId,
  });

  factory ParticipateModel.fromMap(String id, Map<String, dynamic> map) =>
      ParticipateModel(
        id: id,
        userId: map["userId"] ?? '',
        eventId: map["eventId"] ?? '',
      );

  Map<String, dynamic> toMap() => {'userId': userId, 'eventId': eventId};
}
