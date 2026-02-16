import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/transactions/data/transaction_model.dart';
import 'package:fintech55_study/features/transactions/data/transactions_pagination.dart';
import 'package:fintech55_study/features/transactions/data/transactions_repository.dart';

class FakeTransactionsRepository implements TransactionsRepository {
  final List<TransactionModel> _store = [];

  @override
  Future<Result<void>> create({
    required TransactionType type,
    required int amountCents,
    required String category,
    required String note,
  }) async {
    final now = DateTime.now();
    final id = (_store.length + 1).toString();

    _store.insert(
      0,
      TransactionModel(
        id: id,
        type: type,
        amountCents: amountCents,
        category: category,
        note: note,
        createdAt: now,
      ),
    );

    return Result.ok(null);
  }

  @override
  Future<Result<TransactionsPagination>> fetchPage({
    required int limit,
    TransactionsCursor? cursor,
  }) async {
    final items = _sorted();

    int start = 0;

    if (cursor != null) {
      start = items.indexWhere((e) => e.id == cursor.id);
      if (start == -1) {
        start = 0;
      } else {
        start = start + 1;
      }
    }

    final slice = items.skip(start).take(limit).toList();
    final hasMore = (start + slice.length) < items.length;
    final next = slice.isEmpty
        ? null
        : TransactionsCursor(
            createdAt: slice.last.createdAt,
            id: slice.last.id,
          );
    return Result.ok(
      TransactionsPagination(items: items, nextCursor: next, hasMore: hasMore),
    );
  }

  List<TransactionModel> _sorted() {
    final copy = [..._store];
    copy.sort((a, b) {
      final c = b.createdAt.compareTo(a.createdAt);
      if (c != 0) return c;
      return b.id.compareTo(a.id);
    });

    return copy;
  }
}
