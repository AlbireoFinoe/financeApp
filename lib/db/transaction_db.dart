// lib/db/transaction_db.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaction_model.dart';
import 'package:intl/intl.dart';

class TransactionDB {
  TransactionDB._init();
  static final TransactionDB instance = TransactionDB._init();
  static Database? _database;

  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'transaction.db');
    await deleteDatabase(path);
    print('🧹 Database lama dihapus');
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('transaction.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nominal REAL NOT NULL,
        isPemasukan INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        receipt_path TEXT
      )
    ''');
    print('✅ Tabel transactions berhasil dibuat');
  }

  Future<int> insertTransaction(TransactionModel transaksi) async {
    final db = await instance.database;
    return await db.insert('transactions', transaksi.toMap());
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'tanggal DESC');
    return result.map((json) => TransactionModel.fromMap(json)).toList();
  }

  Future<void> clearAll() async {
    final db = await instance.database;
    await db.delete('transactions');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  // Helper: sum total pemasukan / pengeluaran (global)
  Future<double> sumTotal({required bool pemasukan}) async {
    final db = await instance.database;
    final res = await db.rawQuery(
      'SELECT SUM(nominal) as total FROM transactions WHERE isPemasukan = ?',
      [pemasukan ? 1 : 0],
    );
    final value = res.first['total'];
    if (value == null) return 0.0;
    return (value as num).toDouble();
  }

  // Helper: sum by category for current month (useful later)
  Future<double> sumByCategoryThisMonth(String category) async {
    final db = await instance.database;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
    final res = await db.rawQuery('''
      SELECT SUM(nominal) AS total FROM transactions
      WHERE isPemasukan = 0
        AND category = ?
        AND tanggal BETWEEN ? AND ?
    ''', [category, monthStart.toIso8601String(), monthEnd.toIso8601String()]);

    final value = res.first['total'];
    if (value == null) return 0.0;
    return (value as num).toDouble();
  }
}
