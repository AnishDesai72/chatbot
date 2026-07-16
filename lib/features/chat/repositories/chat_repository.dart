import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

/// ChatRepository interfaces with Firestore to read and write conversations and messages.
/// Path convention: conversations/{userId}/chats/{chatId}/messages/{messageId}
class ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Helper to get reference to the chats subcollection for a user.
  CollectionReference _chatsRef(String userId) {
    return _firestore
        .collection('conversations')
        .doc(userId)
        .collection('chats');
  }

  /// Helper to get reference to the messages subcollection of a specific chat.
  CollectionReference _messagesRef(String userId, String chatId) {
    return _chatsRef(userId)
        .doc(chatId)
        .collection('messages');
  }

  /// Creates a new conversation document in Firestore with a placeholder title.
  Future<ConversationModel> createConversation(String userId) async {
    final docRef = _chatsRef(userId).doc();
    final now = DateTime.now();
    
    final newConversation = ConversationModel(
      id: docRef.id,
      userId: userId,
      title: 'New Conversation',
      createdAt: now,
      updatedAt: now,
      lastMessage: null,
    );

    await docRef.set(newConversation.toMap());
    return newConversation;
  }

  /// Streams the list of active conversations for a user, sorted by most recently updated.
  Stream<List<ConversationModel>> getConversations(String userId) {
    return _chatsRef(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ConversationModel.fromDocument(doc))
              .toList();
        });
  }

  /// Deletes a conversation document and all of its nested messages using a Firestore batch write.
  Future<void> deleteConversation(String userId, String chatId) async {
    final batch = _firestore.batch();
    
    // Delete the parent conversation document
    final convDocRef = _chatsRef(userId).doc(chatId);
    batch.delete(convDocRef);

    // Fetch and delete all messages nested under the subcollection
    final messagesSnapshot = await _messagesRef(userId, chatId).get();
    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
    }

    // Commit all deletions atomically
    await batch.commit();
  }

  /// Adds a new message and updates parent conversation metadata atomically in a single batch write.
  Future<MessageModel> addMessage(
    String userId,
    String chatId,
    MessageModel message,
  ) async {
    final batch = _firestore.batch();
    
    // Generate a new document reference with a random Firestore ID
    final messageDocRef = _messagesRef(userId, chatId).doc();
    final messageWithId = message.copyWith(id: messageDocRef.id);

    // Stage the message write
    batch.set(messageDocRef, messageWithId.toMap());

    // Stage the parent conversation metadata updates (lastMessage text & updatedAt timestamp)
    final convDocRef = _chatsRef(userId).doc(chatId);
    batch.update(convDocRef, {
      'lastMessage': message.content,
      'updatedAt': Timestamp.fromDate(message.timestamp),
    });

    // Commit both writes atomically
    await batch.commit();
    return messageWithId;
  }

  /// Streams message history for a specific conversation, ordered chronologically by timestamp.
  Stream<List<MessageModel>> getMessages(String userId, String chatId) {
    return _messagesRef(userId, chatId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MessageModel.fromDocument(doc))
              .toList();
        });
  }

  /// Updates an existing message's content (primarily utilized for streaming AI completions).
  Future<void> updateMessage(
    String userId,
    String chatId,
    String messageId,
    String content, {
    bool isStreaming = false,
  }) async {
    await _messagesRef(userId, chatId).doc(messageId).update({
      'content': content,
      'isStreaming': isStreaming,
    });
  }
}
