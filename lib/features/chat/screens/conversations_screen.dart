import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/animated_theme_toggle.dart';
import '../../../core/utils/result.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/conversation_model.dart';
import '../providers/chat_provider.dart';

/// ConversationsScreen renders the list of chats for the current user.
/// It supports creating new chats (FAB), swipe-to-delete (Dismissible) with
/// an undo mechanism, theme toggling, and logging out.
class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final Set<String> _dismissedIds = {};
  bool _isCreatingChat = false;

  /// Formats a DateTime into a relative text layout (e.g. "Just now", "2m ago", "1h ago", "Jun 10").
  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dateTime.month - 1]} ${dateTime.day}';
    }
  }

  /// Optimistically removes the conversation card from the UI, shows a Snackbar,
  /// and commits the deletion to Firestore unless the user selects "Undo".
  void _handleDismiss(BuildContext context, String userId, ConversationModel conv) {
    setState(() {
      _dismissedIds.add(conv.id);
    });

    final messenger = ScaffoldMessenger.of(context);
    bool undoClicked = false;
    final snackBar = SnackBar(
      content: Text('Deleted "${conv.title.trim().isEmpty ? 'New chat' : conv.title}"'),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          undoClicked = true;
          messenger.hideCurrentSnackBar();
          setState(() {
            _dismissedIds.remove(conv.id);
          });
        },
      ),
      duration: const Duration(seconds: 2),
    );

    messenger.clearSnackBars();
    messenger.showSnackBar(snackBar).closed.then((reason) {
      if (!undoClicked && mounted) {
        ref
            .read(chatRepositoryProvider)
            .deleteConversation(userId, conv.id)
            .catchError((e) {
          if (mounted) {
            messenger.showSnackBar(
              SnackBar(
                content: Text('Failed to delete chat: ${e.toString()}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        });
      }
    });
  }

  /// Creates a new conversation doc in Firestore and routes to the chat details screen.
  Future<void> _handleCreateConversation(String userId) async {
    if (_isCreatingChat) return;

    setState(() {
      _isCreatingChat = true;
    });

    final messenger = ScaffoldMessenger.of(context);

    try {
      final newConv = await ref
          .read(chatRepositoryProvider)
          .createConversation(userId);

      if (!mounted) return;
      context.push('/chat/${newConv.id}');
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to create conversation: ${e.toString()}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingChat = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final userId = user?.uid ?? '';

    if (userId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Conversations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // Theme Switcher
          const AnimatedThemeToggle(),
          // Logout Action
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log Out',
            onPressed: () async {
              final result = await ref.read(authServiceProvider).signOut();
              if (result is Failure<void, String> && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result.error),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ref.watch(chatConversationsStreamProvider(userId: userId)).when(
        error: (error, stack) => Center(
          child: Text(
            'Error loading chats: $error',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        data: (convList) {
          // Filter out locally dismissed items (optimistic delete)
          final conversations = convList
              .where((c) => !_dismissedIds.contains(c.id))
              .toList();

          if (conversations.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.forum_outlined,
                        size: 88,
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Start your first chat',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Create a new conversation to start chatting with the AI assistant. Ask questions, explore ideas, or brainstorm together.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton.icon(
                        icon: _isCreatingChat
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text('Start Chatting'),
                        onPressed: _isCreatingChat
                            ? null
                            : () => _handleCreateConversation(userId),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conv = conversations[index];
              final titleText = conv.title.trim().isEmpty ? 'New chat' : conv.title;
              final lastMsgText = conv.lastMessage ?? 'No messages yet';
              final hasLastMsg = conv.lastMessage != null && conv.lastMessage!.isNotEmpty;
              final timestampText = hasLastMsg ? _formatRelativeTime(conv.updatedAt) : '';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                elevation: 0,
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Dismissible(
                    key: Key(conv.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20.0),
                      color: Theme.of(context).colorScheme.error,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Theme.of(context).colorScheme.onError,
                      ),
                    ),
                    onDismissed: (direction) => _handleDismiss(context, userId, conv),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              titleText,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (timestampText.isNotEmpty)
                            Text(
                              timestampText,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant
                                        .withValues(alpha: 0.6),
                                  ),
                            ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          lastMsgText,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withValues(alpha: hasLastMsg ? 0.75 : 0.4),
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      onTap: () {
                        context.push('/chat/${conv.id}');
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isCreatingChat ? null : () => _handleCreateConversation(userId),
        tooltip: 'New Conversation',
        child: _isCreatingChat
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.add_comment_rounded),
      ),
    );
  }
}
