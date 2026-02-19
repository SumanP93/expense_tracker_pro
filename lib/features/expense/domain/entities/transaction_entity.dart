import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final double amount;
  final String category;
  final String type;
  final DateTime date;
  final String? note;
  final String? receipt;
  final List<String>? tags;
  final String? accountId;
  final bool isRecurring;
  final String? recurringInterval;
  final DateTime createdAt;

  const TransactionEntity({
    required this.id,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    this.note,
    this.receipt,
    this.tags,
    this.accountId,
    this.isRecurring = false,
    this.recurringInterval,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, amount, category, type, date];
}
