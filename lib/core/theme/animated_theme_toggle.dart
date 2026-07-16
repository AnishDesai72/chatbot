import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme_provider.dart';

class AnimatedThemeToggle extends ConsumerWidget {
  const AnimatedThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeNotifierProvider);
    
    // Resolve theme mode if it's set to system
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return IconButton(
      tooltip: 'Toggle Theme',
      onPressed: () {
        ref.read(themeModeNotifierProvider.notifier).toggle();
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          // Blends rotation, scale, and fade animations seamlessly
          return child
              .animate(value: animation.value)
              .scale(begin: const Offset(0.6, 0.6), end: const Offset(1.0, 1.0))
              .rotate(begin: 0.5, end: 1.0)
              .fadeIn(curve: Curves.easeOut);
        },
        child: Icon(
          isDark ? Icons.wb_sunny_rounded : Icons.mode_night_rounded,
          key: ValueKey<bool>(isDark),
          color: isDark ? Colors.amber : Colors.indigo,
        ),
      ),
    );
  }
}
