import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { income, expense }

class TransactionModel {
  TransactionModel({
    required this.id,
    required this.type,
    required this.amountCents,
    required this.category,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final TransactionType type;
  final int amountCents;
  final String category;
  final String note;
  final DateTime createdAt;

  static TransactionType _typeFromString(String v) =>
      v == 'income' ? TransactionType.income : TransactionType.expense;

  static String _typeToString(TransactionType t) =>
      t == TransactionType.income ? 'income' : 'expense';

  Map<String, Object?> toMap() => {
    'type': _typeToString(type),
    'amountCents': amountCents,
    'category': category,
    'note': note,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  static TransactionModel fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    final ts = data['createdAtClient'] as Timestamp?;

    return TransactionModel(
      id: doc.id,
      type: _typeFromString((data['type'] as String?) ?? 'expense'),
      amountCents: (data['amountCents'] as num?)?.toInt() ?? 0,
      category: (data['category'] as String?) ?? 'unknown',
      note: (data['note'] as String?) ?? '',
      createdAt: ts?.toDate() ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
