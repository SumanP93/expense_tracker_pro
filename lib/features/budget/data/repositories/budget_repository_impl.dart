import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';
import '../models/budget_model.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Future<List<BudgetEntity>> getBudgets() async {
    final budgetModels = await localDataSource.getBudgets();
    // Update spent amount for each budget dynamically
    final List<BudgetEntity> budgets = [];
    for (var model in budgetModels) {
      final spent = await localDataSource.getSpentAmount(model.category, model.startDate, model.endDate);
      budgets.add(
        BudgetModel(
          id: model.id,
          category: model.category,
          limitAmount: model.limitAmount,
          period: model.period,
          spent: spent, // Updated spent amount
          startDate: model.startDate,
          endDate: model.endDate,
          alertThreshold: model.alertThreshold,
          createdAt: model.createdAt,
        ),
      );
    }
    return budgets;
  }

  @override
  Future<void> addBudget(BudgetEntity budget) async {
    final model = BudgetModel.fromEntity(budget);
    await localDataSource.addBudget(model);
  }

  @override
  Future<void> updateBudget(BudgetEntity budget) async {
    final model = BudgetModel.fromEntity(budget);
    await localDataSource.updateBudget(model);
  }

  @override
  Future<void> deleteBudget(String id) async {
    await localDataSource.deleteBudget(id);
  }
}
