/// One message in the AI assistant chat.
class ChatMessage {
  final int id;
  final bool
      isUser; // true = navy bubble on the right, false = white bubble on the left
  final String content; // names between **stars** are shown in bold
  final List<int> placeIds; // places mentioned -> "View on map"
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.content,
    required this.placeIds,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      isUser: json['role'] == 'user',
      content: json['content'] as String,
      placeIds: List<int>.from(json['place_ids'] as List? ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
