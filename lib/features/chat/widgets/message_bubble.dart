import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../models/message_model.dart';

/// MessageBubble displays a single chat message inside a speech-bubble shape.
/// Features animations on load, distinct styles for User vs. AI messages,
/// and long-press copying to clipboard with haptic feedback.
class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final int index;

  const MessageBubble({
    super.key,
    required this.message,
    required this.index,
  });

  /// Formats a DateTime object into a user-friendly string (e.g. "12:45 PM").
  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  /// Copies message text to the Clipboard and triggers haptic feedback.
  Future<void> _copyToClipboard(BuildContext context) async {
    await HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: message.content));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Copied to clipboard'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final bubbleColors = Theme.of(context).extension<BubbleColors>();

    // Determine bubble background and text colors
    final backgroundColor = isUser
        ? (bubbleColors?.userBubbleBg ?? Theme.of(context).colorScheme.primary)
        : (bubbleColors?.aiBubbleBg ?? Theme.of(context).colorScheme.surface);

    final textColor = isUser
        ? (bubbleColors?.userBubbleText ?? Colors.white)
        : (bubbleColors?.aiBubbleText ?? Theme.of(context).colorScheme.onSurface);

    // Dynamic border radiuses: User bubble skips bottom-right, AI skips bottom-left
    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isUser ? 16 : 4),
      bottomRight: Radius.circular(isUser ? 4 : 16),
    );

    final child = Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Long Press Wrapper
            GestureDetector(
              onLongPress: () => _copyToClipboard(context),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: borderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  message.content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: textColor,
                        height: 1.4,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Timestamp Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                _formatTime(message.timestamp),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
              ),
            ),
          ],
        ),
      ),
    );

    // Only play the entrance animation if the message was sent/received recently (within the last 10 seconds).
    // This prevents scrolling list recycling from re-triggering animations (which causes scrolling glitches)
    // and ensures that old messages immediately adapt to dark/light theme toggles without flutter_animate child caching bugs.
    final isRecent = DateTime.now().difference(message.timestamp).inSeconds < 10;

    if (isRecent) {
      return child
          .animate()
          .fadeIn(
            delay: (index * 50).clamp(0, 300).ms,
            duration: 300.ms,
            curve: Curves.easeOutCubic,
          )
          .slideY(
            begin: 12 / 100, // Normalized distance
            end: 0,
            curve: Curves.easeOutCubic,
          );
    }

    return child;
  }
}
