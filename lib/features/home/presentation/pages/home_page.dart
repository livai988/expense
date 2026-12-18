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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = user.isAnonymous
        ? 'Compte invité'
        : (user.displayName ?? user.email ?? 'Mon espace');
    final expensesState = ref.watch(expenseStreamProvider);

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
                return Column(
                  children: [
                    for (final expense in expenses) ...[
                      ExpenseCard(
                        expense: expense,
                        onEdit: () => onEditExpense(expense),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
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
