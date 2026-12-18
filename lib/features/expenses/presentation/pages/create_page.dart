import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/expense.dart';
import '../providers/expense_controller.dart';

class CreatePage extends ConsumerStatefulWidget {
  const CreatePage({super.key});

  @override
  ConsumerState<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends ConsumerState<CreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.food;
  DateTime _occurredAt = DateTime.now();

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
        .createExpense(
          title: _titleController.text,
          amountMinorUnits: (amount * 100).round(),
          category: _category,
          occurredAt: _occurredAt,
          notes: _notesController.text,
        );
  }

  void _clearForm() {
    _titleController.clear();
    _amountController.clear();
    _notesController.clear();
    setState(() {
      _category = ExpenseCategory.food;
      _occurredAt = DateTime.now();
    });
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

      final wasCreated =
          previous?.value?.status == ExpenseControllerStatus.created;
      final isCreated = next.value?.status == ExpenseControllerStatus.created;
      if (!wasCreated && isCreated) {
        _clearForm();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dépense créée avec succès.')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle dépense')),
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
                    'Ajouter une dépense',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enregistrez rapidement une dépense dans votre historique.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _titleController,
                    maxLength: 30,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      hintText: 'Exemple : Courses',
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
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Montant',
                      hintText: '0,00',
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
                      labelText: 'Notes',
                      hintText: 'Informations supplémentaires',
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: state.isLoading ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: state.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Créer la dépense'),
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
