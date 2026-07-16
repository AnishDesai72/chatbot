import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../core/utils/result.dart';

/// AuthService encapsulates all Firebase Authentication workflows.
/// All asynchronous actions return type-safe [Result] objects, isolating the UI from raw SDK errors.
class AuthService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(
          serverClientId: '627363978474-38js17g6ho4ki6j9364te7b3tn9bir6o.apps.googleusercontent.com',
        );

  /// Exposes the real-time authentication session state stream.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Retrieves the currently authenticated Firebase user, if any.
  User? get currentUser => _firebaseAuth.currentUser;

  /// Helper to convert FirebaseAuthException codes into friendly, developer-localized error strings.
  String _mapAuthExceptionToString(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak. It must be at least 8 characters long.';
      case 'email-already-in-use':
        return 'An account already exists for this email address.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many request attempts. Please try again later.';
      case 'requires-recent-login':
        return 'This action requires re-authentication. Please log in again.';
      default:
        return e.message ?? 'An unknown authentication error occurred.';
    }
  }

  /// Sign up a new user with email and password, then send verification email.
  Future<Result<User, String>> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        return Success(user);
      }
      return const Failure('Account creation succeeded but user session is null.');
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthExceptionToString(e));
    } catch (e) {
      return Failure('An unexpected error occurred during registration: ${e.toString()}');
    }
  }

  /// Sign in an existing user using email and password.
  Future<Result<User, String>> signInWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        return Success(user);
      }
      return const Failure('Sign-in succeeded but user session is null.');
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthExceptionToString(e));
    } catch (e) {
      return Failure('An unexpected error occurred during sign-in: ${e.toString()}');
    }
  }

  /// Sign out the current user session from Firebase and Google client.
  Future<Result<void, String>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthExceptionToString(e));
    } catch (e) {
      return Failure('An unexpected error occurred during sign-out: ${e.toString()}');
    }
  }

  /// Send a password reset link to the specified email address.
  Future<Result<void, String>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthExceptionToString(e));
    } catch (e) {
      return Failure('An unexpected error occurred during password reset: ${e.toString()}');
    }
  }

  /// Sign in using Google authentication credentials.
  Future<Result<User, String>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Failure('Google sign-in cancelled by user.');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        return Success(user);
      }
      return const Failure('Failed to retrieve user session after Google authentication.');
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthExceptionToString(e));
    } catch (e) {
      return Failure('Google sign-in failed: ${e.toString()}');
    }
  }

  /// Sign in using Apple authentication credentials.
  Future<Result<User, String>> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final OAuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        return Success(user);
      }
      return const Failure('Failed to retrieve user session after Apple authentication.');
    } on FirebaseAuthException catch (e) {
      return Failure(_mapAuthExceptionToString(e));
    } catch (e) {
      return Failure('Apple sign-in failed: ${e.toString()}');
    }
  }
}
