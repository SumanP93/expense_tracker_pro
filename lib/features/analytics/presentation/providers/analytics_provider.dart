import 'package:flutter/foundation.dart';
import '../../../../core/utils/enums/view_status.dart';
import '../../../expense/domain/entities/transaction_entity.dart';
import '../../../expense/domain/repositories/transaction_repository.dart';

class AnalyticsProvider with ChangeNotifier {
  final TransactionRepository repository;

  AnalyticsProvider(this.repository);

  ViewStatus _status = ViewStatus.initial;
  ViewStatus get status => _status;

  String? _error;
  String? get error => _error;

  Map<String, double> _categoryBreakdown = {};
  Map<String, double> get categoryBreakdown => _categoryBreakdown;

  Map<DateTime, double> _dailyTrend = {};
  Map<DateTime, double> get dailyTrend => _dailyTrend;

  double _totalExpense = 0.0;
  double get totalExpense => _totalExpense;

  Future<void> loadAnalyticsData(DateTime start, DateTime end) async {
    try {
      _status = ViewStatus.loading;
      notifyListeners();

      final transactions = await repository.getTransactionsByDateRange(start, end);
      _processData(transactions);

      _status = ViewStatus.success;
    } catch (e) {
      _status = ViewStatus.failure;
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  void _processData(List<TransactionEntity> transactions) {
    _categoryBreakdown = {};
    _dailyTrend = {};
    _totalExpense = 0.0;

    for (var tx in transactions) {
      if (tx.type == 'expense') {
        _totalExpense += tx.amount;

        // Category Breakdown
        _categoryBreakdown[tx.category] = (_categoryBreakdown[tx.category] ?? 0.0) + tx.amount;

        // Daily Trend
        final date = DateTime(tx.date.year, tx.date.month, tx.date.day);
        _dailyTrend[date] = (_dailyTrend[date] ?? 0.0) + tx.amount;
      }
    }
  }
}
