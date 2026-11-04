import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The only user data needed by the presentation layer.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
}

/// A small boundary that lets widget tests replace Firebase without a plugin.
abstract class AuthService {
  Stream<AuthUser?> authStateChanges();

  Future<void> signIn({required String email, required String password});

  Future<void> register({required String email, required String password});

  /// Returns false when the account picker is dismissed.
  Future<bool> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<void> updateDisplayName(String name);
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth);

  final FirebaseAuth _auth;
  late final Future<void> _googleInitialization = GoogleSignIn.instance
      .initialize();
  bool _googleUsed = false;

  @override
  Stream<AuthUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) => user == null
        ? null
        : AuthUser(
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
            photoUrl: user.photoURL,
          ),
  );

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<bool> signInWithGoogle() async {
    if (kIsWeb) {
      await _auth.signInWithPopup(GoogleAuthProvider());
      return true;
    }
    final google = GoogleSignIn.instance;
    await _googleInitialization;
    try {
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw StateError('Google ID token unavailable');
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      _googleUsed = true;
      return true;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleUsed) {
      await GoogleSignIn.instance.signOut();
      _googleUsed = false;
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No signed-in user');
    await user.updateDisplayName(name);
  }
}

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final authServiceProvider = Provider<AuthService>(
  (ref) => FirebaseAuthService(ref.watch(firebaseAuthProvider)),
);

final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authServiceProvider).authStateChanges(),
);

/// Shows a saved name immediately while authStateChanges keeps auth as-is.
class ProfileNameOverride extends Notifier<String?> {
  @override
  String? build() => null;

  void setName(String name) => state = name;
}

final profileNameOverrideProvider =
    NotifierProvider.family<ProfileNameOverride, String?, String>(
      (uid) => ProfileNameOverride(),
    );
