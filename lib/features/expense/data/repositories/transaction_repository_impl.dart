import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    return await localDataSource.getTransactions();
  }

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    final model = TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      category: transaction.category,
      type: transaction.type,
      date: transaction.date,
      note: transaction.note,
      receipt: transaction.receipt,
      tags: transaction.tags,
      accountId: transaction.accountId,
      isRecurring: transaction.isRecurring,
      recurringInterval: transaction.recurringInterval,
      createdAt: transaction.createdAt,
    );
    await localDataSource.addTransaction(model);
  }

  @override
  Future<void> updateTransaction(TransactionEntity transaction) async {
    final model = TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      category: transaction.category,
      type: transaction.type,
      date: transaction.date,
      note: transaction.note,
      receipt: transaction.receipt,
      tags: transaction.tags,
      accountId: transaction.accountId,
      isRecurring: transaction.isRecurring,
      recurringInterval: transaction.recurringInterval,
      createdAt: transaction.createdAt,
    );
    await localDataSource.updateTransaction(model);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await localDataSource.deleteTransaction(id);
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    return await localDataSource.getTransactionsByDateRange(start, end);
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByCategoryAndDate(
    String category,
    DateTime start,
    DateTime end,
  ) async {
    return await localDataSource.getTransactionsByCategoryAndDate(category, start, end);
  }
}
