class Session {
  final String id;
  final String title;
  final String speaker;
  final String track;
  final String room;
  final String timeSlot;
  final String description;

  const Session({
    required this.id,
    required this.title,
    required this.speaker,
    required this.track,
    required this.room,
    required this.timeSlot,
    required this.description,
  });
}