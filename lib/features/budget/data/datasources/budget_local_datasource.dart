import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/budget_model.dart';

abstract class BudgetLocalDataSource {
  Future<List<BudgetModel>> getBudgets();
  Future<void> addBudget(BudgetModel budget);
  Future<void> updateBudget(BudgetModel budget);
  Future<void> deleteBudget(String id);
  Future<double> getSpentAmount(String category, DateTime start, DateTime end);
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  final DatabaseHelper databaseHelper;

  BudgetLocalDataSourceImpl(this.databaseHelper);

  @override
  Future<List<BudgetModel>> getBudgets() async {
    final db = await databaseHelper.database;
    final result = await db.query('budgets');
    return result.map((e) => BudgetModel.fromJson(e)).toList();
  }

  @override
  Future<void> addBudget(BudgetModel budget) async {
    final db = await databaseHelper.database;
    await db.insert('budgets', budget.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> updateBudget(BudgetModel budget) async {
    final db = await databaseHelper.database;
    await db.update('budgets', budget.toJson(), where: 'id = ?', whereArgs: [budget.id]);
  }

  @override
  Future<void> deleteBudget(String id) async {
    final db = await databaseHelper.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<double> getSpentAmount(String category, DateTime start, DateTime end) async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE category = ? AND date BETWEEN ? AND ?',
      [category, start.toIso8601String(), end.toIso8601String()],
    );

    if (result.isNotEmpty && result.first['total'] != null) {
      return result.first['total'] as double;
    }
    return 0.0;
  }
}
