import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../repositories/chat_repository.dart';
import '../services/ai_service.dart';

part 'chat_provider.g.dart';

/// Exposes the ChatRepository instance.
@riverpod
ChatRepository chatRepository(ChatRepositoryRef ref) {
  return ChatRepository();
}

/// Exposes the AIService instance.
@riverpod
AIService aiService(AiServiceRef ref) {
  return AIService();
}

/// Streams the list of conversations for a user.
@riverpod
Stream<List<ConversationModel>> chatConversationsStream(
  ChatConversationsStreamRef ref, {
  required String userId,
}) {
  return ref.watch(chatRepositoryProvider).getConversations(userId);
}

/// Streams message history for a specific conversation.
@riverpod
Stream<List<MessageModel>> chatMessagesStream(
  ChatMessagesStreamRef ref, {
  required String userId,
  required String chatId,
}) {
  return ref.watch(chatRepositoryProvider).getMessages(userId, chatId);
}

/// chatMessagesProvider acts as a placeholder state notifier for managing the chat message history stream.
@riverpod
class ChatMessages extends _$ChatMessages {
  @override
  FutureOr<List<String>> build() async {
    // Returns an empty list placeholder for now
    return [];
  }

  /// Placeholder method to simulate sending a message
  Future<void> sendMessage(String message) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final current = state.value ?? [];
      return [...current, message];
    });
  }
}
