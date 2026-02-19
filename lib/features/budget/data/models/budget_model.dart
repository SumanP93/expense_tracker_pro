import '../../domain/entities/budget_entity.dart';

class BudgetModel extends BudgetEntity {
  const BudgetModel({
    required super.id,
    required super.category,
    required super.limitAmount,
    required super.period,
    required super.spent,
    required super.startDate,
    required super.endDate,
    required super.alertThreshold,
    required super.createdAt,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'],
      category: json['category'],
      limitAmount: json['limitAmount'],
      period: json['period'],
      spent: json['spent'] ?? 0.0,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      alertThreshold: json['alertThreshold'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'limitAmount': limitAmount,
      'period': period,
      'spent': spent,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'alertThreshold': alertThreshold,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory BudgetModel.fromEntity(BudgetEntity entity) {
    return BudgetModel(
      id: entity.id,
      category: entity.category,
      limitAmount: entity.limitAmount,
      period: entity.period,
      spent: entity.spent,
      startDate: entity.startDate,
      endDate: entity.endDate,
      alertThreshold: entity.alertThreshold,
      createdAt: entity.createdAt,
    );
  }
}
