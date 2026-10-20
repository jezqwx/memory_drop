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
  Object? signOutError;
  Completer<void>? signInGate;
  String? lastEmail;
  int signInCalls = 0;
  int registerCalls = 0;
  int signOutCalls = 0;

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
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError case final error?) throw error;
    setUser(null);
  }

  void dispose() => unawaited(_changes.close());
}
