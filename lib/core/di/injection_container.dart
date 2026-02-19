import 'package:get_it/get_it.dart';
import '../../features/expense/data/datasources/transaction_local_datasource.dart';
import '../../features/expense/data/repositories/transaction_repository_impl.dart';
import '../../features/expense/domain/repositories/transaction_repository.dart';
import '../../features/expense/domain/usecases/add_transaction.dart';
import '../../features/expense/domain/usecases/delete_transaction.dart';
import '../../features/expense/domain/usecases/get_transactions.dart';
import '../../features/expense/domain/usecases/update_transaction.dart';
import '../../features/expense/presentation/providers/expense_provider.dart';
import '../../features/budget/data/datasources/budget_local_datasource.dart';
import '../../features/budget/data/repositories/budget_repository_impl.dart';
import '../../features/budget/domain/repositories/budget_repository.dart';
import '../../features/budget/domain/usecases/add_budget.dart';
import '../../features/budget/domain/usecases/get_budgets.dart';
import '../../features/budget/domain/usecases/update_budget.dart';
import '../../features/budget/domain/usecases/delete_budget.dart';
import '../../features/budget/presentation/providers/budget_provider.dart';
import '../../features/analytics/presentation/providers/analytics_provider.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/providers/settings_provider.dart';
import '../database/database_helper.dart';

final getIt = GetIt.instance;

Future<void> initializeDependencies() async {
  // Database
  final databaseHelper = DatabaseHelper();
  await databaseHelper.initDatabase();
  getIt.registerSingleton<DatabaseHelper>(databaseHelper);

  // Data sources
  getIt.registerLazySingleton<TransactionLocalDataSource>(() => TransactionLocalDataSourceImpl(getIt()));
  getIt.registerLazySingleton<BudgetLocalDataSource>(() => BudgetLocalDataSourceImpl(getIt()));
  getIt.registerLazySingleton<SettingsLocalDataSource>(() => SettingsLocalDataSourceImpl());

  // Repositories
  getIt.registerLazySingleton<TransactionRepository>(() => TransactionRepositoryImpl(getIt()));
  getIt.registerLazySingleton<BudgetRepository>(() => BudgetRepositoryImpl(getIt()));
  getIt.registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(getIt()));

  // Use cases
  getIt.registerLazySingleton(() => AddTransaction(getIt()));
  getIt.registerLazySingleton(() => DeleteTransaction(getIt()));
  getIt.registerLazySingleton(() => GetTransactions(getIt()));
  getIt.registerLazySingleton(() => UpdateTransaction(getIt()));
  getIt.registerLazySingleton(() => AddBudget(getIt()));
  getIt.registerLazySingleton(() => GetBudgets(getIt()));
  getIt.registerLazySingleton(() => UpdateBudget(getIt()));
  getIt.registerLazySingleton(() => DeleteBudget(getIt()));

  // Providers
  getIt.registerFactory(
    () => ExpenseProvider(
      addTransaction: getIt(),
      deleteTransaction: getIt(),
      getTransactions: getIt(),
      updateTransaction: getIt(),
    ),
  );
  getIt.registerFactory(
    () => BudgetProvider(
      addBudgetUseCase: getIt(),
      getBudgetsUseCase: getIt(),
      updateBudgetUseCase: getIt(),
      deleteBudgetUseCase: getIt(),
    ),
  );
  getIt.registerFactory(() => AnalyticsProvider(getIt()));
  getIt.registerFactory(() => SettingsProvider(getIt()));
}
