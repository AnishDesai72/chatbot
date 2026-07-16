import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import '../providers/splash_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _lottieController;
  late final AnimationController _exitController;
  bool _hasStartedTransition = false;
  Timer? _safetyTimer;

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(vsync: this);
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Set a safety timeout of 2.5 seconds max
    _safetyTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        _triggerExit();
      }
    });
  }

  @override
  void dispose() {
    _safetyTimer?.cancel();
    _lottieController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  void _triggerExit() async {
    if (_hasStartedTransition) return;
    _hasStartedTransition = true;
    _safetyTimer?.cancel();

    // Trigger the fade-out exit animation
    if (mounted) {
      _exitController.forward();
    }

    // Wait for the exit transition to complete
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    // Set splash state as complete, which will trigger the GoRouter redirect check
    ref.read(splashCompleteProvider.notifier).complete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/lottie/splash.json',
              controller: _lottieController,
              width: 200,
              height: 200,
              onLoaded: (composition) {
                _lottieController
                  ..duration = composition.duration
                  ..forward().then((_) {
                    if (mounted) {
                      _triggerExit();
                    }
                  });
              },
            ),
            const SizedBox(height: 24),
            Text(
              'AI Chat Assistant',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 500.ms, curve: Curves.easeOut)
            .animate(controller: _exitController, autoPlay: false)
            .fadeOut(duration: 300.ms, curve: Curves.easeIn),
      ),
    );
  }
}
