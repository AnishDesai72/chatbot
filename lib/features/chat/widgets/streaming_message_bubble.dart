import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';

/// StreamingMessageBubble displays a real-time streaming AI response.
/// It subscribes to a [Stream<String>] and renders text dynamically as it arrives,
/// appending a custom blinking cursor that disappears when the stream completes.
class StreamingMessageBubble extends StatelessWidget {
  final Stream<String> stream;
  final DateTime? timestamp;

  const StreamingMessageBubble({
    super.key,
    required this.stream,
    this.timestamp,
  });

  /// Formats a DateTime object into a user-friendly string (e.g. "12:45 PM").
  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  /// Copies text to the Clipboard and triggers haptic feedback.
  Future<void> _copyToClipboard(BuildContext context, String text) async {
    if (text.isEmpty) return;
    await HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: text));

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
    final bubbleColors = Theme.of(context).extension<BubbleColors>();

    final backgroundColor = bubbleColors?.aiBubbleBg ?? Theme.of(context).colorScheme.surface;
    final textColor = bubbleColors?.aiBubbleText ?? Theme.of(context).colorScheme.onSurface;

    // AI bubble border radius (skips bottom-left)
    const borderRadius = BorderRadius.only(
      topLeft: Radius.circular(16),
      topRight: Radius.circular(16),
      bottomLeft: Radius.circular(4),
      bottomRight: Radius.circular(16),
    );

    final displayTime = timestamp ?? DateTime.now();

    return StreamBuilder<String>(
      stream: stream,
      builder: (context, snapshot) {
        final text = snapshot.data ?? '';
        final isDone = snapshot.connectionState == ConnectionState.done;

        return Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: () => _copyToClipboard(context, text),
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
                    child: Text.rich(
                      TextSpan(
                        text: text,
                        children: [
                          if (!isDone)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4.0),
                                child: Container(
                                  width: 2,
                                  height: 15,
                                  color: textColor,
                                )
                                    .animate(
                                      onPlay: (controller) =>
                                          controller.repeat(reverse: true),
                                    )
                                    .fadeOut(duration: 450.ms),
                              ),
                            ),
                        ],
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: textColor,
                            height: 1.4,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    _formatTime(displayTime),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                        ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
