import 'package:flutter/foundation.dart';
import '../../../../core/utils/enums/view_status.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/usecases/add_budget.dart';
import '../../domain/usecases/get_budgets.dart';
import '../../domain/usecases/update_budget.dart';
import '../../domain/usecases/delete_budget.dart';

class BudgetProvider with ChangeNotifier {
  final AddBudget addBudgetUseCase;
  final GetBudgets getBudgetsUseCase;
  final UpdateBudget updateBudgetUseCase;
  final DeleteBudget deleteBudgetUseCase;

  List<BudgetEntity> _budgets = [];
  List<BudgetEntity> get budgets => _budgets;

  ViewStatus _status = ViewStatus.initial;
  ViewStatus get status => _status;

  String? _error;
  String? get error => _error;

  BudgetProvider({
    required this.addBudgetUseCase,
    required this.getBudgetsUseCase,
    required this.updateBudgetUseCase,
    required this.deleteBudgetUseCase,
  });

  Future<void> loadBudgets() async {
    try {
      _status = ViewStatus.loading;
      notifyListeners();
      _budgets = await getBudgetsUseCase();
      _status = ViewStatus.success;
    } catch (e) {
      _status = ViewStatus.failure;
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> addBudget(BudgetEntity budget) async {
    try {
      await addBudgetUseCase(budget);
      await loadBudgets();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateBudget(BudgetEntity budget) async {
    try {
      await updateBudgetUseCase(budget);
      await loadBudgets();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await deleteBudgetUseCase(id);
      await loadBudgets();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
