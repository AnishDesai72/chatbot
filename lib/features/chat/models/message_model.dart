import 'package:cloud_firestore/cloud_firestore.dart';

/// MessageRole defines who authored the message (user or assistant).
enum MessageRole {
  user,
  assistant;

  /// Utility to map a raw database string to the typed role enum.
  static MessageRole fromString(String value) {
    if (value == 'user') return MessageRole.user;
    if (value == 'assistant') return MessageRole.assistant;
    throw ArgumentError('Invalid message role: $value');
  }
}

/// MessageModel represents a single message segment within a conversation thread.
class MessageModel {
  final String id;
  final String conversationId;
  final MessageRole role;
  final String content;
  final DateTime timestamp;
  final bool isStreaming;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.timestamp,
    this.isStreaming = false,
  });

  /// Factory to construct a MessageModel from a Firestore DocumentSnapshot.
  factory MessageModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final timestampRaw = data['timestamp'];
    final timestamp = timestampRaw is Timestamp 
        ? timestampRaw.toDate() 
        : DateTime.now();

    return MessageModel(
      id: doc.id,
      conversationId: data['conversationId'] as String? ?? '',
      role: MessageRole.fromString(data['role'] as String? ?? 'user'),
      content: data['content'] as String? ?? '',
      timestamp: timestamp,
      isStreaming: data['isStreaming'] as bool? ?? false,
    );
  }

  /// Converts the instance to a map representation for database writes.
  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'role': role.name,
      'content': content,
      'timestamp': Timestamp.fromDate(timestamp),
      'isStreaming': isStreaming,
    };
  }

  /// Returns a copy of the model with updated fields.
  MessageModel copyWith({
    String? id,
    String? conversationId,
    MessageRole? role,
    String? content,
    DateTime? timestamp,
    bool? isStreaming,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
