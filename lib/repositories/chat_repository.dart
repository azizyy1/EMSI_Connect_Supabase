import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/conversation.dart';
import '../models/message.dart';

class ChatRepository {
  final SupabaseClient client;

  ChatRepository(this.client);

  Future<List<Conversation>> getConversations() async {
    final data = await client
        .from('conversations')
        .select()
        .order('created_at', ascending: false);

    return data.map(Conversation.fromJson).toList();
  }

  Future<Conversation> createConversation(String title) async {
    final user = client.auth.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final data = await client
        .from('conversations')
        .insert({'user_id': user.id, 'title': title})
        .select()
        .single();

    return Conversation.fromJson(data);
  }

  Future<void> deleteConversation(String id) async {
    await client.from('conversations').delete().eq('id', id);
  }

  Future<List<Message>> getMessages(String conversationId) async {
    final data = await client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true);

    return data.map(Message.fromJson).toList();
  }

  Future<Message> addMessage({
    required String conversationId,
    required String role,
    required String content,
  }) async {
    final data = await client
        .from('messages')
        .insert({
          'conversation_id': conversationId,
          'role': role,
          'content': content,
        })
        .select()
        .single();

    return Message.fromJson(data);
  }
}
