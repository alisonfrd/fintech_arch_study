import 'dart:async';

import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/domain/auth_state.dart';

class FakesAuthRepository implements AuthRepository {
  FakesAuthRepository({AuthState initial = AuthState.signedOut})
    : _state = initial;

  final _controller = StreamController<AuthState>.broadcast();
  AuthState _state = AuthState.signedOut;

  @override
  Stream<AuthState> authStateChanges() async* {
    yield _state;
    yield* _controller.stream;
  }

  void _emit(AuthState s) {
    _state = s;
    _controller.add(s);
  }

  @override
  Future<Result<void>> singInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _emit(AuthState.signedIn('fake-uid'));

    return Result.ok(null);
  }

  @override
  Future<Result<void>> singOut() async {
    _emit(AuthState.signedOut);

    return Result.ok(null);
  }

  void dispose() => _controller.close();
}
