import 'package:flutter/material.dart';

import '../../domain/models/expense.dart';

class ExpenseCard extends StatelessWidget {
  const ExpenseCard({super.key, required this.expense, required this.onEdit});

  final Expense expense;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = (expense.amountMinorUnits / 100)
        .toStringAsFixed(2)
        .replaceFirst('.', ',');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _categoryIcon(expense.category),
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_categoryLabel(expense.category)} · '
                    '${MaterialLocalizations.of(context).formatMediumDate(expense.occurredAt)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(expense.notes!, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$amount €',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Modifier la dépense',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(ExpenseCategory category) {
    return switch (category) {
      ExpenseCategory.food => Icons.restaurant_outlined,
      ExpenseCategory.transportation => Icons.directions_car_outlined,
      ExpenseCategory.housing => Icons.home_outlined,
      ExpenseCategory.utilities => Icons.receipt_long_outlined,
      ExpenseCategory.health => Icons.favorite_outline,
      ExpenseCategory.shopping => Icons.shopping_bag_outlined,
      ExpenseCategory.entertainment => Icons.movie_outlined,
      ExpenseCategory.travel => Icons.flight_outlined,
      ExpenseCategory.education => Icons.school_outlined,
      ExpenseCategory.subscriptions => Icons.subscriptions_outlined,
      ExpenseCategory.other => Icons.payments_outlined,
    };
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
