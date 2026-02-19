import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/budget_entity.dart';
import '../providers/budget_provider.dart';

class AddEditBudgetPage extends StatefulWidget {
  final BudgetEntity? budget;

  const AddEditBudgetPage({super.key, this.budget});

  @override
  State<AddEditBudgetPage> createState() => _AddEditBudgetPageState();
}

class _AddEditBudgetPageState extends State<AddEditBudgetPage> {
  final _formKey = GlobalKey<FormState>();
  //late TextEditingController _categoryController;
  late TextEditingController _amountController;
  late String _period;
  late DateTime _startDate;
  late DateTime _endDate;

  String _selectedCategory = 'Food';

  @override
  void initState() {
    super.initState();
    //_categoryController = TextEditingController(text: widget.budget?.category ?? '');
    _amountController = TextEditingController(text: widget.budget?.limitAmount.toString() ?? '');
    _period = widget.budget?.period ?? 'monthly';
    _startDate = widget.budget?.startDate ?? DateTime.now();
    _endDate = widget.budget?.endDate ?? DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    //_categoryController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.budget == null ? 'Add Budget' : 'Edit Budget')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // TextFormField(
              //   controller: _categoryController,
              //   decoration: const InputDecoration(labelText: 'Category'),
              //   validator: (value) => value == null || value.isEmpty ? 'Please enter a category' : null,
              // ),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: AppConstants.defaultCategories
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedCategory = value!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Limit Amount'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter an amount';
                  if (double.tryParse(value) == null) return 'Please enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _period,
                decoration: const InputDecoration(labelText: 'Period'),
                items: const [
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                  DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                ],
                onChanged: (value) {
                  setState(() {
                    _period = value!;
                    // Auto-adjust end date based on period
                    if (_period == 'weekly') {
                      _endDate = _startDate.add(const Duration(days: 7));
                    } else if (_period == 'monthly') {
                      _endDate = DateTime(_startDate.year, _startDate.month + 1, _startDate.day);
                    } else if (_period == 'yearly') {
                      _endDate = DateTime(_startDate.year + 1, _startDate.month, _startDate.day);
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Start Date'),
                subtitle: Text(_startDate.toString().split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _startDate = picked;
                    });
                  }
                },
              ),
              ListTile(
                title: const Text('End Date'),
                subtitle: Text(_endDate.toString().split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _endDate,
                    firstDate: _startDate,
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _endDate = picked;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveBudget,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: Text(widget.budget == null ? 'Create Budget' : 'Update Budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveBudget() {
    if (_formKey.currentState!.validate()) {
      final budget = BudgetEntity(
        id: widget.budget?.id ?? const Uuid().v4(),
        category: _selectedCategory, //_categoryController.text,
        limitAmount: double.parse(_amountController.text),
        period: _period,
        spent: widget.budget?.spent ?? 0.0,
        startDate: _startDate,
        endDate: _endDate,
        createdAt: widget.budget?.createdAt ?? DateTime.now(),
      );

      final provider = Provider.of<BudgetProvider>(context, listen: false);
      if (widget.budget == null) {
        provider.addBudget(budget);
      } else {
        provider.updateBudget(budget);
      }

      Navigator.pop(context);
    }
  }
}
