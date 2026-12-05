import 'package:flutter/foundation.dart';

/// The signed-in user. With Firebase this comes from FirebaseAuth's User
/// (uid + email); the uid is the key of users/{uid} in Firestore.
class AppUser {
  const AppUser({required this.uid, required this.email});

  final String uid;
  final String email;
}

/// Error with a message that can be shown to the user as is.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Sign in / register / sign out. The app listens to it (AuthGate in
/// main.dart): signed out -> LoginPage, signed in -> home.
///
/// This is a MOCK that accepts any valid e-mail and password and forgets
/// the user when the app restarts. To connect Firebase, keep the method
/// names and replace each body with the FirebaseAuth call written in the
/// comment above it; catch FirebaseAuthException and throw
/// AuthException(messageForCode(e.code)).
class AuthRepository extends ChangeNotifier {
  AuthRepository._();

  static final AuthRepository instance = AuthRepository._();

  AppUser? _user;

  AppUser? get currentUser => _user;
  bool get isSignedIn => _user != null;

  // Firebase: FirebaseAuth.instance.authStateChanges().listen((user) {
  //   _user = user == null ? null : AppUser(uid: user.uid, email: user.email!);
  //   notifyListeners();
  // });  (in the constructor; Firebase also remembers the login)

  // Firebase: await FirebaseAuth.instance.signInWithEmailAndPassword(
  //   email: email, password: password);
  Future<void> signIn({required String email, required String password}) async {
    await _fakeNetworkDelay();
    _checkInput(email, password);
    _signInLocally(email);
  }

  // Firebase: await FirebaseAuth.instance.createUserWithEmailAndPassword(
  //   email: email, password: password);
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _fakeNetworkDelay();
    _checkInput(email, password);
    _signInLocally(email);
  }

  // Firebase: await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  Future<void> sendPasswordReset(String email) async {
    await _fakeNetworkDelay();
    if (!isValidEmail(email)) {
      throw AuthException(messageForCode('invalid-email'));
    }
  }

  // Firebase: await FirebaseAuth.instance.signOut();
  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }

  /// Friendly text for FirebaseAuthException.code values.
  static String messageForCode(String code) {
    return switch (code) {
      'invalid-email' => 'That e-mail address doesn\'t look right.',
      'weak-password' => 'Password must be at least 6 characters.',
      'email-already-in-use' => 'An account with this e-mail already exists.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'E-mail or password is incorrect.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Try again in a few minutes.',
      'network-request-failed' => 'No internet connection.',
      _ => 'Something went wrong. Please try again.',
    };
  }

  static bool isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

  // ---- mock helpers, delete when Firebase is connected ----

  Future<void> _fakeNetworkDelay() =>
      Future.delayed(const Duration(milliseconds: 600));

  void _checkInput(String email, String password) {
    if (!isValidEmail(email)) {
      throw AuthException(messageForCode('invalid-email'));
    }
    if (password.length < 6) {
      throw AuthException(messageForCode('weak-password'));
    }
  }

  void _signInLocally(String email) {
    final clean = email.trim().toLowerCase();
    _user = AppUser(uid: 'local-${clean.hashCode}', email: clean);
    notifyListeners();
  }
}
