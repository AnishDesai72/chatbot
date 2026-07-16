// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$chatRepositoryHash() => r'7956fc1edca9bb8f22bf4cb09bc189b02b36af89';

/// Exposes the ChatRepository instance.
///
/// Copied from [chatRepository].
@ProviderFor(chatRepository)
final chatRepositoryProvider = AutoDisposeProvider<ChatRepository>.internal(
  chatRepository,
  name: r'chatRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$chatRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ChatRepositoryRef = AutoDisposeProviderRef<ChatRepository>;
String _$aiServiceHash() => r'2548d21e34c5f0b508401a9be74dc821d16bff8a';

/// Exposes the AIService instance.
///
/// Copied from [aiService].
@ProviderFor(aiService)
final aiServiceProvider = AutoDisposeProvider<AIService>.internal(
  aiService,
  name: r'aiServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$aiServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AiServiceRef = AutoDisposeProviderRef<AIService>;
String _$chatConversationsStreamHash() =>
    r'3b6ebcb1b80928408314b0c7905ced759e6bf15d';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Streams the list of conversations for a user.
///
/// Copied from [chatConversationsStream].
@ProviderFor(chatConversationsStream)
const chatConversationsStreamProvider = ChatConversationsStreamFamily();

/// Streams the list of conversations for a user.
///
/// Copied from [chatConversationsStream].
class ChatConversationsStreamFamily
    extends Family<AsyncValue<List<ConversationModel>>> {
  /// Streams the list of conversations for a user.
  ///
  /// Copied from [chatConversationsStream].
  const ChatConversationsStreamFamily();

  /// Streams the list of conversations for a user.
  ///
  /// Copied from [chatConversationsStream].
  ChatConversationsStreamProvider call({required String userId}) {
    return ChatConversationsStreamProvider(userId: userId);
  }

  @override
  ChatConversationsStreamProvider getProviderOverride(
    covariant ChatConversationsStreamProvider provider,
  ) {
    return call(userId: provider.userId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'chatConversationsStreamProvider';
}

/// Streams the list of conversations for a user.
///
/// Copied from [chatConversationsStream].
class ChatConversationsStreamProvider
    extends AutoDisposeStreamProvider<List<ConversationModel>> {
  /// Streams the list of conversations for a user.
  ///
  /// Copied from [chatConversationsStream].
  ChatConversationsStreamProvider({required String userId})
    : this._internal(
        (ref) => chatConversationsStream(
          ref as ChatConversationsStreamRef,
          userId: userId,
        ),
        from: chatConversationsStreamProvider,
        name: r'chatConversationsStreamProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$chatConversationsStreamHash,
        dependencies: ChatConversationsStreamFamily._dependencies,
        allTransitiveDependencies:
            ChatConversationsStreamFamily._allTransitiveDependencies,
        userId: userId,
      );

  ChatConversationsStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    Stream<List<ConversationModel>> Function(
      ChatConversationsStreamRef provider,
    )
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ChatConversationsStreamProvider._internal(
        (ref) => create(ref as ChatConversationsStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<ConversationModel>> createElement() {
    return _ChatConversationsStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatConversationsStreamProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ChatConversationsStreamRef
    on AutoDisposeStreamProviderRef<List<ConversationModel>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _ChatConversationsStreamProviderElement
    extends AutoDisposeStreamProviderElement<List<ConversationModel>>
    with ChatConversationsStreamRef {
  _ChatConversationsStreamProviderElement(super.provider);

  @override
  String get userId => (origin as ChatConversationsStreamProvider).userId;
}

String _$chatMessagesStreamHash() =>
    r'bc7b54e33d4d6c976c9413fadf4c55006b93ba0c';

/// Streams message history for a specific conversation.
///
/// Copied from [chatMessagesStream].
@ProviderFor(chatMessagesStream)
const chatMessagesStreamProvider = ChatMessagesStreamFamily();

/// Streams message history for a specific conversation.
///
/// Copied from [chatMessagesStream].
class ChatMessagesStreamFamily extends Family<AsyncValue<List<MessageModel>>> {
  /// Streams message history for a specific conversation.
  ///
  /// Copied from [chatMessagesStream].
  const ChatMessagesStreamFamily();

  /// Streams message history for a specific conversation.
  ///
  /// Copied from [chatMessagesStream].
  ChatMessagesStreamProvider call({
    required String userId,
    required String chatId,
  }) {
    return ChatMessagesStreamProvider(userId: userId, chatId: chatId);
  }

  @override
  ChatMessagesStreamProvider getProviderOverride(
    covariant ChatMessagesStreamProvider provider,
  ) {
    return call(userId: provider.userId, chatId: provider.chatId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'chatMessagesStreamProvider';
}

/// Streams message history for a specific conversation.
///
/// Copied from [chatMessagesStream].
class ChatMessagesStreamProvider
    extends AutoDisposeStreamProvider<List<MessageModel>> {
  /// Streams message history for a specific conversation.
  ///
  /// Copied from [chatMessagesStream].
  ChatMessagesStreamProvider({required String userId, required String chatId})
    : this._internal(
        (ref) => chatMessagesStream(
          ref as ChatMessagesStreamRef,
          userId: userId,
          chatId: chatId,
        ),
        from: chatMessagesStreamProvider,
        name: r'chatMessagesStreamProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$chatMessagesStreamHash,
        dependencies: ChatMessagesStreamFamily._dependencies,
        allTransitiveDependencies:
            ChatMessagesStreamFamily._allTransitiveDependencies,
        userId: userId,
        chatId: chatId,
      );

  ChatMessagesStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
    required this.chatId,
  }) : super.internal();

  final String userId;
  final String chatId;

  @override
  Override overrideWith(
    Stream<List<MessageModel>> Function(ChatMessagesStreamRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ChatMessagesStreamProvider._internal(
        (ref) => create(ref as ChatMessagesStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
        chatId: chatId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<MessageModel>> createElement() {
    return _ChatMessagesStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ChatMessagesStreamProvider &&
        other.userId == userId &&
        other.chatId == chatId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);
    hash = _SystemHash.combine(hash, chatId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ChatMessagesStreamRef
    on AutoDisposeStreamProviderRef<List<MessageModel>> {
  /// The parameter `userId` of this provider.
  String get userId;

  /// The parameter `chatId` of this provider.
  String get chatId;
}

class _ChatMessagesStreamProviderElement
    extends AutoDisposeStreamProviderElement<List<MessageModel>>
    with ChatMessagesStreamRef {
  _ChatMessagesStreamProviderElement(super.provider);

  @override
  String get userId => (origin as ChatMessagesStreamProvider).userId;
  @override
  String get chatId => (origin as ChatMessagesStreamProvider).chatId;
}

String _$chatMessagesHash() => r'b580f2b2e31dfc069b276527157006c093fc5094';

/// chatMessagesProvider acts as a placeholder state notifier for managing the chat message history stream.
///
/// Copied from [ChatMessages].
@ProviderFor(ChatMessages)
final chatMessagesProvider =
    AutoDisposeAsyncNotifierProvider<ChatMessages, List<String>>.internal(
      ChatMessages.new,
      name: r'chatMessagesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$chatMessagesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ChatMessages = AutoDisposeAsyncNotifier<List<String>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
