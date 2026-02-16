import 'package:fintech55_study/features/transactions/data/transaction_model.dart';

class TransactionsCursor {
  TransactionsCursor({required this.createdAt, required this.id});

  final String id;
  final DateTime createdAt;
}

class TransactionsPagination {
  TransactionsPagination({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<TransactionModel> items;
  final TransactionsCursor? nextCursor;
  final bool hasMore;
}
