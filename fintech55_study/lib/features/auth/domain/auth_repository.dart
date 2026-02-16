import 'package:fintech55_study/features/auth/domain/auth_state.dart';

import '../../../core/result/result.dart';

abstract class AuthRepository {
  Stream<AuthState> authStateChanges();

  Future<Result<void>> singInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<Result<void>> singOut();
}
