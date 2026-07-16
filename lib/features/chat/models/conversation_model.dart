import 'package:cloud_firestore/cloud_firestore.dart';

/// ConversationModel represents a single multi-turn chat conversation thread.
class ConversationModel {
  final String id;
  final String userId;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? lastMessage;

  const ConversationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
  });

  /// Factory to construct a ConversationModel from a Firestore DocumentSnapshot.
  factory ConversationModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    // Safely parse Firestore Timestamp fields to DateTime
    final createdAtRaw = data['createdAt'];
    final createdAt = createdAtRaw is Timestamp 
        ? createdAtRaw.toDate() 
        : DateTime.now();

    final updatedAtRaw = data['updatedAt'];
    final updatedAt = updatedAtRaw is Timestamp 
        ? updatedAtRaw.toDate() 
        : DateTime.now();

    return ConversationModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? 'New Conversation',
      createdAt: createdAt,
      updatedAt: updatedAt,
      lastMessage: data['lastMessage'] as String?,
    );
  }

  /// Converts the instance to a map representation for database updates.
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      // Map to Firestore Timestamps for native date handling
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'lastMessage': lastMessage,
    };
  }

  /// Returns a copy of the model with updated fields.
  ConversationModel copyWith({
    String? id,
    String? userId,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? lastMessage,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}
