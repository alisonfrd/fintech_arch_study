import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/presentation/login_params.dart';
import 'package:fintech55_study/features/auth/presentation/login_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepo extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepo repo;
  late LoginViewmodel vm;

  setUp(() {
    repo = MockAuthRepo();
    vm = LoginViewmodel(authRepository: repo);
  });

  test('signIn: quando o repo retorna Ok, command completa sem erro', () async {
    when(
      () => repo.singInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Result.ok(null));

    await vm.signIn.execute(
      LoginParams(email: 'abs@gmail.com', password: '11211'),
    );

    expect(vm.signIn.completed, true);
    expect(vm.signIn.error, false);
    expect(vm.signIn.exception, isNull);
  });

  test('signIn: quando o repo retorna Err, command expõe Exception', () async {
    when(
      () => repo.singInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => Result.err(Exception('auth/wrong-password')));

    await vm.signIn.execute(
      LoginParams(email: 'abs@gmail.com', password: '11211'),
    );

    expect(vm.signIn.completed, false);
    expect(vm.signIn.error, true);
    expect(vm.signIn.exception.toString(), contains('wrong-password'));
  });
}
