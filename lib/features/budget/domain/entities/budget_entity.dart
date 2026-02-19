import 'package:equatable/equatable.dart';

class BudgetEntity extends Equatable {
  final String id;
  final String category;
  final double limitAmount;
  final String period;
  final double spent;
  final DateTime startDate;
  final DateTime endDate;
  final double alertThreshold;
  final DateTime createdAt;

  const BudgetEntity({
    required this.id,
    required this.category,
    required this.limitAmount,
    required this.period,
    required this.spent,
    required this.startDate,
    required this.endDate,
    this.alertThreshold = 0.8,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, category, limitAmount];
}
