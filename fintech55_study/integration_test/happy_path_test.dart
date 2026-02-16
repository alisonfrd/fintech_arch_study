import 'package:fintech55_study/app/app_factory.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/presentation/login_viewmodel.dart';
import 'package:fintech55_study/features/auth/presentation/session_viewmodel.dart';
import 'package:fintech55_study/features/transactions/data/transactions_repository.dart';
import 'package:fintech55_study/features/transactions/presentation/transactions_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'fakes/fake_transactions_repository.dart';
import 'fakes/fakes_auth_repository.dart';

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
  Duration step = const Duration(milliseconds: 50),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(step);
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timeout esperando por: $finder');
}

// Se você usa Analytics/Perf no router/repo real, aqui você pode
// ou não registrá-los (desde que não estejam sendo exigidos).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('happy path: login -> criar transacao -> aparece na lista', (
    tester,
  ) async {
    final fakeAuth = FakesAuthRepository();
    final fakeTx = FakeTransactionsRepository();

    final providers = <SingleChildWidget>[
      Provider<AuthRepository>(create: (_) => fakeAuth),
      ChangeNotifierProvider(
        create: (ctx) =>
            SessionViewmodel(authRepository: ctx.read<AuthRepository>()),
      ),
      ChangeNotifierProvider(
        create: (ctx) =>
            LoginViewmodel(authRepository: ctx.read<AuthRepository>()),
      ),

      Provider<TransactionsRepository>(create: (_) => fakeTx),
      ChangeNotifierProvider(
        create: (ctx) =>
            TransactionsViewModel(repo: ctx.read<TransactionsRepository>()),
      ),
    ];

    await tester.pumpWidget(buildApp(providers: providers));
    await pumpUntilFound(tester, find.byKey(const Key('login_email')));

    // Login
    await tester.enterText(find.byKey(const Key('login_email')), 'a@a.com');
    await tester.enterText(find.byKey(const Key('login_password')), '123');
    await tester.tap(find.byKey(const Key('login_submit')));
    await pumpUntilFound(tester, find.text('Dashboard'));

    // Agora deve estar no dashboard
    expect(find.text('Dashboard'), findsOneWidget);

    // Navegar para transações (adicione um botão no Dashboard para isso)
    await tester.tap(find.byKey(const Key('go_transactions')));
    await pumpUntilFound(tester, find.text('Transações'));

    expect(find.text('Transações'), findsOneWidget);

    // Criar transação
    await tester.tap(find.byKey(const Key('tx_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('tx_amount')), '12.34');
    await tester.enterText(find.byKey(const Key('tx_category')), 'Food');
    await tester.tap(find.byKey(const Key('tx_save')));
    await tester.pumpAndSettle();

    // Ver item na lista
    expect(find.text('Food'), findsOneWidget);
  });
}
