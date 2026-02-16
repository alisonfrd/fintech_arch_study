import 'dart:async';

import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/domain/auth_state.dart';

class FakesAuthRepository implements AuthRepository {
  FakesAuthRepository() {
    _controller.add(AuthState.signedOut);
  }

  final _controller = StreamController<AuthState>.broadcast();
  AuthState _state = AuthState.signedOut;

  @override
  Stream<AuthState> authStateChanges() => _controller.stream;

  @override
  Future<Result<void>> singInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _state = AuthState.signedIn('fake-uid');
    _controller.add(_state);
    return Result.ok(null);
  }

  @override
  Future<Result<void>> singOut() async {
    _state = AuthState.signedOut;
    _controller.add(_state);
    return Result.ok(null);
  }

  void dispose() => _controller.close();
}
