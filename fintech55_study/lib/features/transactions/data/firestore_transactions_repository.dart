import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintech55_study/core/result/result.dart';
import 'package:fintech55_study/features/transactions/data/transaction_model.dart';
import 'package:fintech55_study/features/transactions/data/transactions_pagination.dart';
import 'package:fintech55_study/features/transactions/data/transactions_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreTransactionsRepository implements TransactionsRepository {
  FirestoreTransactionsRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  }) : _firestore = firestore,
       _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not authenticated');
    return uid;
  }

  DocumentReference<Map<String, dynamic>> _userDoc() =>
      _firestore.collection('users').doc(_uid);

  CollectionReference<Map<String, dynamic>> _txCol() =>
      _userDoc().collection('transactions');

  @override
  Future<Result<void>> create({
    required TransactionType type,
    required int amountCents,
    required String category,
    required String note,
  }) async {
    try {
      final now = DateTime.now();
      final model = TransactionModel(
        id: 'temp',
        type: type,
        amountCents: amountCents,
        category: category,
        note: note,
        createdAt: now,
      );

      await _txCol().add(model.toMap());
      return Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.err(Exception('firestore/${e.code}'));
    } catch (e) {
      return Result.err(Exception('firestore/unknown'));
    }
  }

  @override
  Future<Result<TransactionsPagination>> fetchPage({
    required int limit,
    TransactionsCursor? cursor,
  }) async {
    try {
      var q = _txCol()
          .orderBy('createdAt', descending: true)
          .orderBy(FieldPath.documentId, descending: true)
          .limit(limit);

      if (cursor != null) {
        q = q.startAfter([Timestamp.fromDate(cursor.createdAt), cursor.id]);
      }

      final snap = await q.get();
      final docs = snap.docs;

      final items = docs.map(TransactionModel.fromDoc).toList();

      final hasMore = docs.length == limit;
      final next = docs.isEmpty
          ? null
          : TransactionsCursor(
              createdAt: items.last.createdAt,
              id: items.last.id,
            );
      return Result.ok(
        TransactionsPagination(
          hasMore: hasMore,
          items: items,
          nextCursor: next,
        ),
      );
    } on FirebaseException catch (e) {
      return Result.err(Exception('firestore/${e.code}'));
    } catch (e) {
      return Result.err(Exception('firestore/unknown'));
    }
  }

  @override
  Future<Result<int>> fetchBalanceCents() async {
    try {
      final snap = await _userDoc().get();
      final data = snap.data();
      final balance = (data?['balanceCents'] as num?)?.toInt() ?? 0;
      return Result.ok(balance);
    } on FirebaseException catch (e) {
      return Result.err(Exception('firestore/${e.code}'));
    } catch (e) {
      return Result.err(Exception('firestore/unknown'));
    }
  }
}
