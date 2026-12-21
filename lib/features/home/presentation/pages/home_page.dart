import 'package:expense/features/expenses/presentation/providers/expense_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../expenses/domain/models/expense.dart';
import '../../../expenses/presentation/providers/expense_pagination_controller.dart';
import '../../../expenses/presentation/widgets/expense_card.dart';

class HomePage extends ConsumerStatefulWidget {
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
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const double _loadMoreThreshold = 200;

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      ref.read(expensePaginationControllerProvider.notifier).loadNextPage();
    }
  }

  void _onDeleteExpense(Expense expense) {
    final controller = ref.read(expenseControllerProvider.notifier);
    controller.deleteExpense(expense);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final title = user.isAnonymous
        ? 'Compte invité'
        : (user.displayName ?? user.email ?? 'Mon espace');
    final expensesState = ref.watch(expensePaginationControllerProvider);

    ref.listen(expenseControllerProvider, (previous, next) {
      if (next.hasError && next.error is ExpenseFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text((next.error as ExpenseFailure).message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }

      final previousDeletionCount = previous?.value?.deletionCount ?? 0;
      final deletionCount = next.value?.deletionCount ?? 0;
      if (deletionCount > previousDeletionCount) {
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
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          child: Icon(
                            user.isAnonymous
                                ? Icons.person_outline
                                : Icons.person,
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
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...expensesState.when(
              data: (pagination) {
                final expenses = pagination.items;
                if (expenses.isEmpty) {
                  return const [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 32,
                        ),
                        child: Center(
                          child: Text('Aucune dépense pour le moment.'),
                        ),
                      ),
                    ),
                  ];
                }

                return [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList.separated(
                      itemCount: expenses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final expense = expenses[index];
                        return Dismissible(
                          key: ValueKey(expense.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => _onDeleteExpense(expense),
                          background: Container(color: Colors.redAccent),
                          child: ExpenseCard(
                            expense: expense,
                            onEdit: () => widget.onEditExpense(expense),
                          ),
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: pagination.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : const SizedBox.shrink(),
                    ),
                  ),
                ];
              },
              loading: () => const [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              ],
              error: (_, _) => const [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                    child: Center(
                      child: Text('Impossible de charger les dépenses.'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
