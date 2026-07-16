import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';

/// TypingIndicator renders a standard speech-bubble showing three bouncing dots
/// indicating that the AI assistant is formulating a response.
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final bubbleColors = Theme.of(context).extension<BubbleColors>();
    
    // Extrapolate styling from theme configurations
    final backgroundColor = bubbleColors?.aiBubbleBg ?? Theme.of(context).colorScheme.surface;
    final dotColor = bubbleColors?.aiBubbleText?.withValues(alpha: 0.5) ?? 
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);

    // Dynamic border radiuses matching AI bubble (left-aligned)
    const borderRadius = BorderRadius.only(
      topLeft: Radius.circular(16),
      topRight: Radius.circular(16),
      bottomLeft: Radius.circular(4),
      bottomRight: Radius.circular(16),
    );

    // Build a single bouncing dot with looping animations
    Widget buildDot(int index) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: dotColor,
          shape: BoxShape.circle,
        ),
      )
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          // Scale bouncing animation
          .scaleXY(
            begin: 0.6,
            end: 1.2,
            duration: 600.ms,
            curve: Curves.easeInOut,
            delay: (index * 150).ms,
          )
          // Opacity fade animation matching the bounce
          .fadeIn(
            begin: 0.3,
            duration: 600.ms,
            curve: Curves.easeInOut,
            delay: (index * 150).ms,
          );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildDot(0),
            const SizedBox(width: 6),
            buildDot(1),
            const SizedBox(width: 6),
            buildDot(2),
          ],
        ),
      ),
    );
  }
}
