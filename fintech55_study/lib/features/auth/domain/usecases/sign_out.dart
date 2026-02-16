import 'package:fintech55_study/features/auth/domain/auth_repository.dart';

class SignOut {
  SignOut(this._repo);
  final AuthRepository _repo;

  Future<void> call() => _repo.singOut();
}
