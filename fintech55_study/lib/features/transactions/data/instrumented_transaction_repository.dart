import 'package:fintech55_study/core/observability/analytics.dart';
import 'package:fintech55_study/core/observability/performance.dart';
import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/transactions/data/transaction_model.dart';
import 'package:fintech55_study/features/transactions/data/transactions_pagination.dart';
import 'package:fintech55_study/features/transactions/data/transactions_repository.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class InstrumentedTransactionRepository implements TransactionsRepository {
  InstrumentedTransactionRepository({
    required TransactionsRepository inner,
    required PerfService pref,
    required AnalyticsService analyticsService,
  }) : _inner = inner,
       _perf = pref,
       _analyticsService = analyticsService;

  final TransactionsRepository _inner;
  final PerfService _perf;
  final AnalyticsService _analyticsService;

  @override
  Future<Result<void>> create({
    required TransactionType type,
    required int amountCents,
    required String category,
    required String note,
  }) async {
    final r = await _perf.trace('tx_create', () {
      return _inner.create(
        type: type,
        amountCents: amountCents,
        category: category,
        note: note,
      );
    });

    if (r is Err<void>) {
      FirebaseCrashlytics.instance.recordError(
        r.error,
        StackTrace.current,
        reason: 'tx_create_failed',
      );
    } else {
      await _analyticsService.logEvent(
        'tx_create',
        params: {'type': type.name, 'amountCents': amountCents},
      );
    }

    return r;
  }

  @override
  Future<Result<TransactionsPagination>> fetchPage({
    required int limit,
    TransactionsCursor? cursor,
  }) async {
    final r = await _perf.trace('tx_fetch_page', () {
      return _inner.fetchPage(limit: limit, cursor: cursor);
    });

    if (r is Err<TransactionsPagination>) {
      FirebaseCrashlytics.instance.recordError(
        r.error,
        StackTrace.current,
        reason: 'txt_fetch_page_failed',
      );
    } else {
      await _analyticsService.logEvent(
        'tx_fetch_page',
        params: {'limit': limit},
      );
    }

    return r;
  }

  @override
  Future<Result<int>> fetchBalanceCents() async {
    return _perf.trace('tx_balance_fetch', () async {
      final r = await _inner.fetchBalanceCents();
      if (r is Err<int>) {
        FirebaseCrashlytics.instance.recordError(
          r.error,
          StackTrace.current,
          reason: 'txt_fetch_balance_failed',
        );
      } else {
        await _analyticsService.logEvent('tx_balance_fetch');
      }
      return r;
    });
  }
}
