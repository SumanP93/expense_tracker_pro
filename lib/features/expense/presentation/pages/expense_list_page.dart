import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../../../../core/utils/currency_utils.dart';

import 'add_expense_page.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Transactions')),
      body: Consumer<ExpenseProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.transactions.isEmpty) {
            return const Center(child: Text('No transactions yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.transactions.length,
            itemBuilder: (context, index) {
              final transaction = provider.transactions[index];
              final isExpense = transaction.type == 'expense';

              return Dismissible(
                key: Key(transaction.id),
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => provider.removeTransaction(transaction.id),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AddExpensePage(transactionToEdit: transaction)),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: isExpense ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                      child: Icon(isExpense ? Icons.remove : Icons.add, color: isExpense ? Colors.red : Colors.green),
                    ),
                    title: Text(transaction.category),
                    subtitle: Text(
                      transaction.note ?? '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
                    ),
                    trailing: Text(
                      '${isExpense ? '-' : '+'} ${CurrencyUtils.formatCurrency(transaction.amount)}',
                      style: TextStyle(color: isExpense ? Colors.red : Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
