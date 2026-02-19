import 'dart:convert';
import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.amount,
    required super.category,
    required super.type,
    required super.date,
    super.note,
    super.receipt,
    super.tags,
    super.accountId,
    super.isRecurring,
    super.recurringInterval,
    required super.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      category: json['category'],
      type: json['type'],
      date: DateTime.parse(json['date']),
      note: json['note'],
      receipt: json['receipt'],
      tags: json['tags'] != null ? List<String>.from(jsonDecode(json['tags'])) : null,
      accountId: json['accountId'],
      isRecurring: json['isRecurring'] == 1,
      recurringInterval: json['recurringInterval'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'type': type,
      'date': date.toIso8601String(),
      'note': note,
      'receipt': receipt,
      'tags': tags != null ? jsonEncode(tags) : null,
      'accountId': accountId,
      'isRecurring': isRecurring ? 1 : 0,
      'recurringInterval': recurringInterval,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
