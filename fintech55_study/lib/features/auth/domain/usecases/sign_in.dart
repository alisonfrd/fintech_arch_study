import 'package:fintech55_study/features/auth/domain/auth_repository.dart';

class SignIn {
  const SignIn(this._repo);
  final AuthRepository _repo;

  Future<void> call({required String email, required String password}) {
    return _repo.singInWithEmailAndPassword(email: email, password: password);
  }
}
