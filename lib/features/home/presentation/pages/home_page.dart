import 'package:expense/features/expenses/presentation/providers/expense_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../expenses/domain/models/expense.dart';
import '../../../expenses/presentation/providers/expense_stream_provider.dart';
import '../../../expenses/presentation/widgets/expense_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({
    super.key,
    required this.user,
    required this.onSignOut,
    required this.onEditExpense,
  });

  final User user;
  final Future<void> Function() onSignOut;
  final void Function(Expense expense) onEditExpense;

  void onDeleteExpense(WidgetRef ref, Expense expense) {
    final controller = ref.read(expenseControllerProvider.notifier);
    controller.deleteExpense(expense);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = user.isAnonymous
        ? 'Compte invité'
        : (user.displayName ?? user.email ?? 'Mon espace');
    final expensesState = ref.watch(expenseStreamProvider);

    ref.listen(expenseControllerProvider, (previous, next) {
      if (next.hasError && next.error is ExpenseFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text((next.error as ExpenseFailure).message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }

      final previousdeletionCount = previous?.value?.deletionCount ?? 0;
      final deletionCount = next.value?.deletionCount ?? 0;
      if (deletionCount > previousdeletionCount) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dépense supprimée avec succès.')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  child: Icon(
                    user.isAnonymous ? Icons.person_outline : Icons.person,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.isAnonymous
                            ? 'Vous utilisez une session anonyme.'
                            : 'Connexion réussie.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Mes dépenses',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            expensesState.when(
              data: (expenses) {
                if (expenses.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text('Aucune dépense pour le moment.'),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: expenses.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return Dismissible(
                      key: ValueKey(expense.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (direction) {
                        onDeleteExpense(ref, expense);
                      },
                      background: Container(color: Colors.redAccent),
                      child: ExpenseCard(
                        expense: expense,
                        onEdit: () => onEditExpense(expense),
                      ),
                    );
                  },
                );
              },

              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('Impossible de charger les dépenses.'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
