import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintech55_study/core/observability/analytics.dart';
import 'package:fintech55_study/core/observability/performance.dart';
import 'package:fintech55_study/features/auth/data/fireabse_auth_repository.dart';
import 'package:fintech55_study/features/auth/domain/auth_repository.dart';
import 'package:fintech55_study/features/auth/presentation/login_viewmodel.dart';
import 'package:fintech55_study/features/auth/presentation/session_viewmodel.dart';
import 'package:fintech55_study/features/transactions/data/firestore_transactions_repository.dart';
import 'package:fintech55_study/features/transactions/data/instrumented_transaction_repository.dart';
import 'package:fintech55_study/features/transactions/data/transactions_repository.dart';
import 'package:fintech55_study/features/transactions/presentation/transactions_viewmodel.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

List<SingleChildWidget> buildProviders() {
  return [
    // Firebase instances
    Provider(create: (_) => FirebaseAuth.instance),
    Provider(create: (_) => FirebaseFirestore.instance),
    Provider(create: (_) => FirebaseAnalytics.instance),
    Provider(create: (_) => FirebasePerformance.instance),

    // Services
    Provider(
      create: (context) => AnalyticsService(context.read<FirebaseAnalytics>()),
    ),
    Provider(create: (_) => PerfService(FirebasePerformance.instance)),

    // Repositories
    Provider<TransactionsRepository>(
      create: (context) {
        final base = FirestoreTransactionsRepository(
          firestore: context.read<FirebaseFirestore>(),
          auth: context.read<FirebaseAuth>(),
        );

        return InstrumentedTransactionRepository(
          inner: base,
          pref: context.read<PerfService>(),
          analyticsService: context.read<AnalyticsService>(),
        );
      },
    ),

    Provider<AuthRepository>(
      create: (context) => FirebaseAuthRepository(context.read<FirebaseAuth>()),
    ),

    // ViewModels
    ChangeNotifierProvider(
      create: (context) =>
          TransactionsViewModel(repo: context.read<TransactionsRepository>()),
    ),

    ChangeNotifierProvider(
      create: (context) =>
          SessionViewmodel(authRepository: context.read<AuthRepository>()),
    ),
    ChangeNotifierProvider(
      create: (context) =>
          LoginViewmodel(authRepository: context.read<AuthRepository>()),
    ),
  ];
}
