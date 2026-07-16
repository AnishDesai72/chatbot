import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/result.dart';
import '../../../core/utils/validators.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../providers/chat_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../../../core/theme/animated_theme_toggle.dart';

/// ChatScreen displays a scrollable transcript of messages for a specific conversation,
/// provides a text input bar to compose and send messages, renders the AI typing
/// indicator, and handles stream updates and error states.
class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isValid = false;
  bool _isResponding = false;
  String? _errorMessage;
  String? _lastMessageId;
  List<MessageModel> _latestMessages = [];
  late final AnimationController _sendButtonAnimationController;
  bool _showScrollToBottom = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _scrollController.addListener(_onScroll);
    _sendButtonAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _scrollController.removeListener(_onScroll);
    _controller.dispose();
    _scrollController.dispose();
    _sendButtonAnimationController.dispose();
    super.dispose();
  }

  /// Listens to scroll position to show/hide the scroll-to-bottom FAB.
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final threshold = 200.0;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final show = (maxScroll - currentScroll) > threshold;

    if (show != _showScrollToBottom) {
      setState(() {
        _showScrollToBottom = show;
      });
    }
  }

  /// Listens to input text changes to dynamically compute form validation.
  void _onTextChanged() {
    final isValid = validateChatMessage(_controller.text) == null;
    if (isValid != _isValid) {
      setState(() {
        _isValid = isValid;
      });
    }
  }

  /// Automatically scrolls to the bottom of the messages list with animation.
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Handles sending the message: saves to Firestore, invokes the Cloud Function, and updates results.
  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    setState(() {
      _isValid = false;
      _errorMessage = null;
    });

    final user = ref.read(authServiceProvider).currentUser;
    final userId = user?.uid;
    if (userId == null) {
      setState(() {
        _errorMessage = 'Session expired. Please log in again.';
      });
      return;
    }

    final userMessage = MessageModel(
      id: '',
      conversationId: widget.chatId,
      role: MessageRole.user,
      content: text,
      timestamp: DateTime.now(),
      isStreaming: false,
    );

    // Snapshot the current list context before updating local widget status
    final currentHistory = List<MessageModel>.from(_latestMessages);

    setState(() {
      _isResponding = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    try {
      // 1. Save user message to Firestore
      final savedUserMessage = await ref
          .read(chatRepositoryProvider)
          .addMessage(userId, widget.chatId, userMessage);

      // 2. Query history to submit (append the saved message containing database ID)
      final history = [...currentHistory, savedUserMessage];

      // 3. Call remote AI service completion
      final result = await ref.read(aiServiceProvider).sendMessage(
            conversationId: widget.chatId,
            history: history,
          );

      if (!mounted) return;

      switch (result) {
        case Success(value: final reply):
          final aiMessage = MessageModel(
            id: '',
            conversationId: widget.chatId,
            role: MessageRole.assistant,
            content: reply,
            timestamp: DateTime.now(),
            isStreaming: false,
          );
          // 4. Save AI completion response to Firestore
          await ref
              .read(chatRepositoryProvider)
              .addMessage(userId, widget.chatId, aiMessage);
          break;
        case Failure(error: final error):
          setState(() {
            _errorMessage = error;
          });
          break;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to process message: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResponding = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? '';
    final isSendEnabled = _isValid && !_isResponding;

    if (userId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: ref.watch(chatConversationsStreamProvider(userId: userId)).when(
              data: (convs) {
                final currentConv = convs.firstWhere(
                  (c) => c.id == widget.chatId,
                  orElse: () => ConversationModel(
                    id: widget.chatId,
                    userId: userId,
                    title: 'Chat',
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  ),
                );
                return Text(
                  currentConv.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                );
              },
              loading: () => const Text(
                'Loading...',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              error: (error, stack) => const Text(
                'Chat',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        centerTitle: true,
        actions: const [
          AnimatedThemeToggle(),
        ],
      ),
      body: Column(
        children: [
          // Dismissible Error Banner
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Theme.of(context).colorScheme.errorContainer,
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onErrorContainer,
                          ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _errorMessage = null;
                      });
                    },
                  ),
                ],
              ),
            ),

          // Messages stream view
          Expanded(
            child: ref.watch(chatMessagesStreamProvider(userId: userId, chatId: widget.chatId)).when(
              error: (error, stack) => Center(
                child: Text(
                  'Error loading messages: $error',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              data: (messages) {
                _latestMessages = messages;

                // Trigger auto-scroll on new message arrivals
                if (messages.isNotEmpty) {
                  final lastMsg = messages.last;
                  if (lastMsg.id != _lastMessageId) {
                    _lastMessageId = lastMsg.id;
                    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                  }
                }

                // Render beautiful welcoming empty state if no messages exist yet
                if (messages.isEmpty && !_isResponding) {
                  return Center(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 72,
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Start a Conversation',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Type a message below to start chatting with your personalized AI assistant.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                    height: 1.4,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Stack(
                  children: [
                    ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: messages.length + (_isResponding ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length) {
                          return const TypingIndicator();
                        }
                        return MessageBubble(
                          message: messages[index],
                          index: index,
                        );
                      },
                    ),
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: IgnorePointer(
                        ignoring: !_showScrollToBottom,
                        child: GestureDetector(
                          onTap: _scrollToBottom,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Scroll to latest',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_downward_rounded,
                                  size: 16,
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(target: _showScrollToBottom ? 1.0 : 0.0)
                            .fadeIn(duration: 200.ms)
                            .scale(
                              begin: const Offset(0.8, 0.8),
                              end: const Offset(1.0, 1.0),
                              curve: Curves.easeOutBack,
                            ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Bottom input panel
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: 5,
                      minLines: 1,
                      keyboardType: TextInputType.multiline,
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.6),
                            ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: isSendEnabled
                        ? () {
                            HapticFeedback.lightImpact();
                            _sendButtonAnimationController.forward(from: 0.0);
                            _handleSend();
                          }
                        : null,
                    child: Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSendEnabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: isSendEnabled
                            ? Colors.white
                            : Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.3),
                      ),
                    )
                        .animate(
                          controller: _sendButtonAnimationController,
                          autoPlay: false,
                        )
                        .scale(
                          begin: const Offset(1.0, 1.0),
                          end: const Offset(0.9, 0.9),
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.easeOut,
                        )
                        .then()
                        .scale(
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1.0, 1.0),
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.elasticOut,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
