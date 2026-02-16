import 'dart:async';

import 'package:fintech55_study/core/command/command.dart';
import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/domain/auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SessionViewmodel extends ChangeNotifier {
  SessionViewmodel({required AuthRepository authRepository})
    : _repo = authRepository {
    state = AuthState.uninitialized;

    _sub = _repo.authStateChanges().listen((s) {
      state = s;
      notifyListeners();
    });

    signOut = Command0<void>(_signOut);
  }
  final AuthRepository _repo;
  StreamSubscription<AuthState>? _sub;

  late AuthState state;

  bool get initialized => state.initialized;
  bool get isAuthenticated => state.isAuthenticated;

  late final Command0<void> signOut;

  Future<Result<void>> _signOut() => _repo.singOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
