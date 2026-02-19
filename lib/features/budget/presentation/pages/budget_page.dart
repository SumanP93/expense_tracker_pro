import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/enums/view_status.dart';
import '../providers/budget_provider.dart';
import 'add_edit_budget_page.dart';

class BudgetPage extends StatelessWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: Consumer<BudgetProvider>(
        builder: (context, provider, child) {
          if (provider.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.status == ViewStatus.failure) {
            return Center(child: Text('Error: ${provider.error}'));
          }

          if (provider.budgets.isEmpty) {
            return const Center(child: Text('No budgets set. Tap + to add one.'));
          }

          return ListView.builder(
            itemCount: provider.budgets.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final budget = provider.budgets[index];
              final progress = budget.spent / budget.limitAmount;
              final isOverBudget = progress > 1.0;
              final isAlert = progress >= budget.alertThreshold;

              Color progressColor = Colors.green;
              if (isOverBudget) {
                progressColor = Colors.red;
              } else if (isAlert) {
                progressColor = Colors.orange;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(budget.category, style: Theme.of(context).textTheme.titleMedium),
                          Text(budget.period.toUpperCase(), style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        backgroundColor: Colors.grey[200],
                        color: progressColor,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Spent: ${NumberFormat.currency(symbol: '₹').format(budget.spent)}',
                            style: TextStyle(
                              color: isOverBudget ? Colors.red : null,
                              fontWeight: isOverBudget ? FontWeight.bold : null,
                            ),
                          ),
                          Text('Limit: ${NumberFormat.currency(symbol: '₹').format(budget.limitAmount)}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => AddEditBudgetPage(budget: budget)),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              provider.deleteBudget(budget.id);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEditBudgetPage()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
