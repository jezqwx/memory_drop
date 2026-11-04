import 'dart:async';

import 'package:memory_drop/presentation/providers/auth_provider.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({String? initialEmail, String initialUid = 'test-user'})
    : _uid = initialUid,
      _user = initialEmail == null
          ? null
          : AuthUser(uid: initialUid, email: initialEmail);

  String _uid;

  final _changes = StreamController<AuthUser?>.broadcast(sync: true);
  AuthUser? _user;
  Object? signInError;
  Object? registerError;
  Object? googleError;
  bool googleResult = true;
  Object? resetError;
  Object? signOutError;
  Object? updateDisplayNameError;
  Completer<void>? signInGate;
  Completer<void>? resetGate;
  String? lastEmail;
  int signInCalls = 0;
  int registerCalls = 0;
  int googleCalls = 0;
  int resetCalls = 0;
  String? resetEmail;
  int signOutCalls = 0;
  int updateDisplayNameCalls = 0;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  void setUser(String? email, {String? uid}) {
    if (uid != null) _uid = uid;
    _user = email == null ? null : AuthUser(uid: _uid, email: email);
    _changes.add(_user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    lastEmail = email;
    if (signInGate case final gate?) await gate.future;
    if (signInError case final error?) throw error;
    setUser(email);
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    registerCalls++;
    lastEmail = email;
    if (registerError case final error?) throw error;
    setUser(email);
  }

  @override
  Future<bool> signInWithGoogle() async {
    googleCalls++;
    if (googleError case final error?) throw error;
    if (!googleResult) return false;
    setUser('google@example.com');
    return true;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetCalls++;
    resetEmail = email;
    if (resetGate case final gate?) await gate.future;
    if (resetError case final error?) throw error;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError case final error?) throw error;
    setUser(null);
  }

  @override
  Future<void> updateDisplayName(String name) async {
    updateDisplayNameCalls++;
    if (updateDisplayNameError case final error?) throw error;
    final user = _user;
    if (user == null) throw StateError('No signed-in user');
    _user = AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: name,
      photoUrl: user.photoUrl,
    );
  }

  void dispose() => unawaited(_changes.close());
}
