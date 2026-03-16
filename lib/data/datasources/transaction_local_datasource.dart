import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../../core/constants/app_constants.dart';
import '../models/transaction_model.dart';

class TransactionLocalDataSource {
  final DatabaseHelper dbHelper;

  TransactionLocalDataSource(this.dbHelper);

  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await dbHelper.database;
    await db.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await dbHelper.database;
    // SQL JOIN to get category name
    final maps = await db.rawQuery('''
      SELECT 
        t.id,
        t.amount,
        t.note,
        t.type,
        t.category_id,
        t.timestamp,
        t.is_synced,
        t.is_deleted,
        c.name as category_name
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.is_deleted = 0
      ORDER BY t.timestamp DESC
    ''');
    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<List<TransactionModel>> getRecentTransactions() async {
    final db = await dbHelper.database;
    // SQL JOIN to get category name
    final maps = await db.rawQuery('''
      SELECT 
        t.id,
        t.amount,
        t.note,
        t.type,
        t.category_id,
        t.timestamp,
        t.is_synced,
        t.is_deleted,
        c.name as category_name
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.is_deleted = 0
      ORDER BY t.timestamp DESC
      LIMIT ?
    ''', [AppConstants.recentTransactionsLimit]);
    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<List<TransactionModel>> getUnsyncedTransactions() async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'transactions',
      where: 'is_synced = ? AND is_deleted = ?',
      whereArgs: [0, 0],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<List<TransactionModel>> getDeletedTransactions() async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'transactions',
      where: 'is_deleted = ?',
      whereArgs: [1],
    );
    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await dbHelper.database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> markAsSynced(List<String> ids) async {
    final db = await dbHelper.database;
    for (final id in ids) {
      await db.update(
        'transactions',
        {'is_synced': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> deleteTransaction(String id) async {
    final db = await dbHelper.database;
    await db.update(
      'transactions',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> permanentlyDeleteTransactions(List<String> ids) async {
    final db = await dbHelper.database;
    await db.delete(
      'transactions',
      where: 'id IN (${ids.map((_) => '?').join(',')})',
      whereArgs: ids,
    );
  }

  Future<double> getTotalExpense() async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'debit' AND is_deleted = 0
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalIncome() async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'credit' AND is_deleted = 0
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getMonthlyExpense() async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = 'debit' 
        AND is_deleted = 0
        AND strftime('%Y-%m', timestamp) = strftime('%Y-%m', 'now')
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}

