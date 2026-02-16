import 'dart:async';

import 'package:fintech55_study/features/auth/domain/usecases/sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/usecases/sign_out.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required Stream<User?> authState,
    required SignIn signIn,
    required SignOut signOut,
  }) : _authState = authState,
       _signIn = signIn,
       _signOut = signOut {
    _sub = _authState.listen((u) {
      user = u;
    });
  }
  final Stream<User?> _authState;
  final SignIn _signIn;
  final SignOut _signOut;

  StreamSubscription<User?>? _sub;

  User? user;
  bool isSigningIn = false;
  String? signInError;

  bool get isAuthenticated => user != null;

  Future<void> signIn(String email, String password) async {
    isSigningIn = true;
    signInError = null;
    notifyListeners();

    try {
      await _signIn(email: email, password: password);
    } catch (e) {
      signInError = 'Falha ao autenticar. Verifique email e senha';
    } finally {
      isSigningIn = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _signOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
