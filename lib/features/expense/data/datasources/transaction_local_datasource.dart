import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/transaction_model.dart';

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<void> addTransaction(TransactionModel transaction);
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime start, DateTime end);
  Future<List<TransactionModel>> getTransactionsByCategoryAndDate(String category, DateTime start, DateTime end);
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final DatabaseHelper databaseHelper;

  TransactionLocalDataSourceImpl(this.databaseHelper);

  @override
  Future<List<TransactionModel>> getTransactions() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('transactions', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => TransactionModel.fromJson(maps[i]));
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await databaseHelper.database;
    await db.insert('transactions', transaction.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await databaseHelper.database;
    await db.update('transactions', transaction.toJson(), where: 'id = ?', whereArgs: [transaction.id]);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    final db = await databaseHelper.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => TransactionModel.fromJson(maps[i]));
  }

  @override
  Future<List<TransactionModel>> getTransactionsByCategoryAndDate(String category, DateTime start, DateTime end) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'category = ? AND date BETWEEN ? AND ?',
      whereArgs: [category, start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => TransactionModel.fromJson(maps[i]));
  }
}
