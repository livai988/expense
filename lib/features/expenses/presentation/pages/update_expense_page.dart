import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/expense.dart';
import '../providers/expense_controller.dart';

class UpdateExpensePage extends ConsumerStatefulWidget {
  const UpdateExpensePage({super.key, required this.expense});

  final Expense expense;

  @override
  ConsumerState<UpdateExpensePage> createState() => _UpdateExpensePageState();
}

class _UpdateExpensePageState extends ConsumerState<UpdateExpensePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late ExpenseCategory _category;
  late DateTime _occurredAt;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.expense.title);
    _amountController = TextEditingController(
      text: (widget.expense.amountMinorUnits / 100)
          .toStringAsFixed(2)
          .replaceFirst('.', ','),
    );
    _notesController = TextEditingController(text: widget.expense.notes);
    _category = widget.expense.category;
    _occurredAt = widget.expense.occurredAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selectedDate != null) {
      setState(() => _occurredAt = selectedDate);
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;

    final amount = double.parse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    await ref
        .read(expenseControllerProvider.notifier)
        .updateExpense(
          widget.expense.copyWith(
            title: _titleController.text,
            amountMinorUnits: (amount * 100).round(),
            category: _category,
            occurredAt: _occurredAt,
            notes: _notesController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseControllerProvider);

    ref.listen(expenseControllerProvider, (previous, next) {
      if (next.hasError && next.error is ExpenseFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text((next.error as ExpenseFailure).message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }

      final previousUpdateCount = previous?.value?.updateCount ?? 0;
      final updateCount = next.value?.updateCount ?? 0;
      if (updateCount > previousUpdateCount) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dépense modifiée avec succès.')),
        );
        context.pop();
      }
    });

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier la dépense')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Modifier votre dépense',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _titleController,
                    maxLength: 30,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      prefixIcon: Icon(Icons.receipt_long_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Saisissez un titre.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Montant',
                      prefixIcon: Icon(Icons.euro_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final text = value?.trim().replaceAll(',', '.');
                      if (text == null || text.isEmpty) {
                        return 'Saisissez un montant.';
                      }
                      final amount = double.tryParse(text);
                      if (amount == null || amount <= 0) {
                        return 'Le montant doit être supérieur à zéro.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ExpenseCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      prefixIcon: Icon(Icons.category_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final category in ExpenseCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(_categoryLabel(category)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _selectDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(_occurredAt),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _submit,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Enregistrer les modifications'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(ExpenseCategory category) {
    return switch (category) {
      ExpenseCategory.food => 'Alimentation',
      ExpenseCategory.transportation => 'Transport',
      ExpenseCategory.housing => 'Logement',
      ExpenseCategory.utilities => 'Factures',
      ExpenseCategory.health => 'Santé',
      ExpenseCategory.shopping => 'Achats',
      ExpenseCategory.entertainment => 'Loisirs',
      ExpenseCategory.travel => 'Voyages',
      ExpenseCategory.education => 'Éducation',
      ExpenseCategory.subscriptions => 'Abonnements',
      ExpenseCategory.other => 'Autre',
    };
  }
}
