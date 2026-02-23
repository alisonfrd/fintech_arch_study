import 'package:fintech55_study/core/command/command.dart';
import 'package:fintech55_study/features/transactions/data/transaction_model.dart';
import 'package:fintech55_study/features/transactions/data/transactions_pagination.dart';
import 'package:fintech55_study/features/transactions/data/transactions_repository.dart';
import 'package:flutter/widgets.dart';

import '../../../core/result/result.dart';

class TransactionsViewModel extends ChangeNotifier {
  TransactionsViewModel({required TransactionsRepository repo}) : _repo = repo {
    loadBalance = Command0<void>(_loadBalance);
    loadFirstPage = Command0<void>(_loadFirst);
    loadMore = Command0<void>(_loadMore);
    create = Command1<CreateTxParams, void>(_create);
  }

  final TransactionsRepository _repo;

  final int _pageSize = 20;

  int balanceCents = 0;
  List<TransactionModel> items = [];
  TransactionsCursor? _cursor;
  bool hasMore = true;

  late final Command0<void> loadBalance;
  late final Command0<void> loadFirstPage;
  late final Command0<void> loadMore;
  late final Command1<CreateTxParams, void> create;

  Future<Result<void>> _loadBalance() async {
    final r = await _repo.fetchBalanceCents();
    return r.fold(
      onOk: (b) {
        balanceCents = b;
        notifyListeners();
        return Result.ok(null);
      },
      onError: (e) => Result.err(e),
    );
  }

  Future<Result<void>> _loadFirst() async {
    final r = await _repo.fetchPage(limit: _pageSize);

    return r.fold(
      onOk: (page) {
        items = page.items;
        _cursor = page.nextCursor;
        hasMore = page.hasMore;
        notifyListeners();
        return Result.ok(null);
      },
      onError: (e) => Result.err(e),
    );
  }

  Future<Result<void>> _loadMore() async {
    if (!hasMore || _cursor == null) return Result.ok(null);

    final r = await _repo.fetchPage(limit: _pageSize, cursor: _cursor);

    return r.fold(
      onOk: (page) {
        items = [...items, ...page.items];
        _cursor = page.nextCursor;
        hasMore = page.hasMore;
        notifyListeners();
        return Result.ok(null);
      },
      onError: (e) => Result.err(e),
    );
  }

  Future<Result<void>> _create(CreateTxParams p) async {
    final r = await _repo.create(
      type: p.type,
      amountCents: p.amountCents,
      category: p.category,
      note: p.note,
    );

    //após criar carrega a primeira pagina
    if (r is Ok<void>) {
      return _loadFirst();
    }
    return r;
  }
}

class CreateTxParams {
  const CreateTxParams({
    required this.type,
    required this.amountCents,
    required this.category,
    required this.note,
  });

  final TransactionType type;
  final int amountCents;
  final String category;
  final String note;
}
