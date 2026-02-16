import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/domain/auth_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/result/result.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthState> authStateChanges() async* {
    await for (final user in _auth.authStateChanges()) {
      yield user == null ? AuthState.signedOut : AuthState.signedIn(user.uid);
    }
  }

  @override
  Future<Result<void>> singInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return Result.ok(null);
    } on FirebaseAuthException catch (e) {
      //Error codes: referencia oficial
      return Result.err(Exception('auth/${e.code}'));
    } catch (e) {
      return Result.err(Exception('auth/unknown'));
    }
  }

  @override
  Future<Result<void>> singOut() async {
    try {
      await _auth.signOut();
      return Result.ok(null);
    } catch (e) {
      return Result.err(Exception('auth/signout_failed'));
    }
  }
}
