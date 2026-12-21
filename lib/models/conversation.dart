class Conversation {
  final String id;
  final String userId;
  final String title;
  final DateTime createdAt;

  const Conversation({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
