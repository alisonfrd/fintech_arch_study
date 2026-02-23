import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/transactions/data/transaction_model.dart';
import 'package:fintech55_study/features/transactions/data/transactions_pagination.dart';

abstract class TransactionsRepository {
  Future<Result<int>> fetchBalanceCents();

  Future<Result<TransactionsPagination>> fetchPage({
    required int limit,
    TransactionsCursor? cursor,
  });

  Future<Result<void>> create({
    required TransactionType type,
    required int amountCents,
    required String category,
    required String note,
  });
}
