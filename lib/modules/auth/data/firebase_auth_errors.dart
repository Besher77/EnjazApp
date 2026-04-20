import 'package:firebase_auth/firebase_auth.dart';

/// Maps [FirebaseAuthException] codes to translation keys (`.tr`).
String mapFirebaseAuthException(FirebaseAuthException e) {
  switch (e.code) {
    case 'email-already-in-use':
      return 'auth_email_taken';
    case 'invalid-email':
      return 'validation_email_invalid';
    case 'weak-password':
      return 'validation_password_short';
    case 'user-disabled':
      return 'auth_login_failed';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'auth_login_failed';
    case 'network-request-failed':
      return 'auth_network_error';
    case 'too-many-requests':
      return 'auth_verify_too_many_requests';
    default:
      return 'auth_error_generic';
  }
}
