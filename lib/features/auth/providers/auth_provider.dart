import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/auth_service.dart';

part 'auth_provider.g.dart';

/// authServiceProvider exposes the AuthService instance.
@riverpod
AuthService authService(AuthServiceRef ref) {
  return AuthService();
}

/// authStateProvider exposes the real-time authentication state stream from Firebase.
@riverpod
Stream<User?> authState(AuthStateRef ref) {
  return ref.watch(authServiceProvider).authStateChanges;
}
