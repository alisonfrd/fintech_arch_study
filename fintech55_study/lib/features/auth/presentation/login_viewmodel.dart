import 'package:fintech55_study/core/command/command.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/presentation/login_params.dart';
import 'package:flutter/material.dart';

import '../../../core/result/result.dart';

class LoginViewmodel extends ChangeNotifier {
  LoginViewmodel({required AuthRepository authRepository})
    : _repo = authRepository {
    signIn = Command1<LoginParams, void>(_signIn);
  }
  late final Command1<LoginParams, void> signIn;

  final AuthRepository _repo;

  Future<Result<void>> _signIn(LoginParams p) {
    return _repo.singInWithEmailAndPassword(
      email: p.email,
      password: p.password,
    );
  }
}
