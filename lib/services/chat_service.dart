import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_message.dart';

/// The AI Travel Assistant (Nefertari).
/// The "brain" lives on the server in the "assistant" Edge Function.
class ChatService {
  ChatService._();
  static final ChatService instance = ChatService._();

  final SupabaseClient _db = Supabase.instance.client;

  /// Old messages of this user, oldest first.
  Future<List<ChatMessage>> fetchHistory() async {
    final List<dynamic> rows = await _db
        .from('chat_messages')
        .select()
        .order('created_at')
        .order('id');
    return rows
        .map((row) => ChatMessage.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Sends the question to the server and returns Nefertari's answer.
  /// (The server saves both the question and the answer in the database.)
  Future<ChatMessage> sendMessage(String text) async {
    try {
      final response =
          await _db.functions.invoke('assistant', body: {'message': text});
      return ChatMessage.fromJson(
          response.data['reply'] as Map<String, dynamic>);
    } on FunctionException catch (e) {
      final details = e.details;
      throw Exception(details is Map && details['error'] != null
          ? details['error'].toString()
          : 'Nefertari is busy right now. Please try again.');
    }
  }

  /// Deletes the whole conversation of this user.
  Future<void> clearHistory() async {
    await _db
        .from('chat_messages')
        .delete()
        .gte('id', 0); // RLS -> only MY messages
  }
}
