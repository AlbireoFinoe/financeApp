// lib/models/transaction_model.dart
class TransactionModel {
  final int? id;
  final double nominal;
  final bool isPemasukan;
  final DateTime tanggal;
  final String category;
  final String? note;
  final String? receiptPath;

  TransactionModel({
    this.id,
    required this.nominal,
    required this.isPemasukan,
    required this.tanggal,
    required this.category,
    this.note,
    this.receiptPath,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nominal': nominal,
        'isPemasukan': isPemasukan ? 1 : 0,
        'tanggal': tanggal.toIso8601String(),
        'category': category,
        'note': note,
        'receipt_path': receiptPath,
      };

  factory TransactionModel.fromMap(Map<String, dynamic> m) => TransactionModel(
        id: m['id'] as int?,
        nominal: (m['nominal'] as num).toDouble(),
        isPemasukan: (m['isPemasukan'] as int) == 1,
        tanggal: DateTime.parse(m['tanggal'] as String),
        category: m['category'] as String? ?? 'Kebutuhan',
        note: m['note'] as String?,
        receiptPath: m['receipt_path'] as String?,
      );
}
