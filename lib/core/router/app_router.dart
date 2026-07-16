import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/sign_up_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/chat/screens/conversations_screen.dart';
import '../../features/splash/providers/splash_provider.dart';
import '../../features/splash/screens/splash_screen.dart';

part 'app_router.g.dart';

/// Helper to build a snappy fade-only transition page (for tab/auth routes).
Page<void> _buildFadePage({required Widget child, required GoRouterState state}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Animate(
            value: animation.value,
            effects: const [FadeEffect(begin: 0.0, end: 1.0)],
            child: child!,
          );
        },
        child: child,
      );
    },
  );
}

/// Helper to build a snappy fade+slide-up transition page (for forward navigation auth -> chat).
Page<void> _buildFadeSlideUpPage({required Widget child, required GoRouterState state}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Animate(
            value: animation.value,
            effects: const [
              FadeEffect(begin: 0.0, end: 1.0),
              SlideEffect(
                begin: Offset(0, 0.12),
                end: Offset.zero,
                curve: Curves.easeOutCubic,
              ),
            ],
            child: child!,
          );
        },
        child: child,
      );
    },
  );
}

/// Helper to build a snappy slide-left transition page (reverses to slide-right on pop).
Page<void> _buildSlideLeftPage({required Widget child, required GoRouterState state}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return Animate(
            value: animation.value,
            effects: const [
              SlideEffect(
                begin: Offset(1.0, 0.0),
                end: Offset.zero,
                curve: Curves.easeOutCubic,
              ),
            ],
            child: child!,
          );
        },
        child: child,
      );
    },
  );
}

/// appRouterRef provider defines our central routing graph.
/// By watching [authStateProvider], GoRouter will automatically re-evaluate
/// and re-trigger redirects when Firebase Auth state changes.
@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authStateAsync = ref.watch(authStateProvider);
  final isSplashComplete = ref.watch(splashCompleteProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final currentPath = state.matchedLocation;
      final isSplashRoute = currentPath == '/splash';

      // 1. If splash animation hasn't completed, stay on splash screen
      if (!isSplashComplete) {
        return isSplashRoute ? null : '/splash';
      }

      // If auth state is loading, let Splash Screen stay shown.
      if (authStateAsync.isLoading) {
        return '/splash';
      }

      final user = authStateAsync.value;
      final isAuthenticated = user != null;

      final isAuthRoute = currentPath == '/login' ||
          currentPath == '/signup' ||
          currentPath == '/forgot-password';

      // 2. Unauthenticated users -> Redirect to login (unless trying to sign up or recover password)
      if (!isAuthenticated) {
        if (isAuthRoute) return null;
        return '/login';
      }

      // 3. Authenticated -> Direct away from auth/splash routes to chats homepage
      if (isAuthRoute || isSplashRoute) {
        return '/chats';
      }

      // Allow navigation to proceeding routes (e.g. /chats, /chat/:id)
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/signup',
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) => _buildFadePage(
          state: state,
          child: const ForgotPasswordScreen(),
        ),
      ),

      GoRoute(
        path: '/chats',
        pageBuilder: (context, state) => _buildFadeSlideUpPage(
          state: state,
          child: const ConversationsScreen(),
        ),
      ),
      GoRoute(
        path: '/chat/:id',
        pageBuilder: (context, state) {
          final chatId = state.pathParameters['id'] ?? '';
          return _buildSlideLeftPage(
            state: state,
            child: ChatScreen(chatId: chatId),
          );
        },
      ),
    ],
  );
}
