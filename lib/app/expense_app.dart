import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/data/providers/auth_providers.dart';
import '../features/auth/presentation/providers/auth_controller.dart';
import 'router/app_router.dart';
import 'router/auth_refresh_notifier.dart';

class ExpenseApp extends ConsumerStatefulWidget {
  const ExpenseApp({super.key});

  @override
  ConsumerState<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends ConsumerState<ExpenseApp> {
  late final AuthRefreshNotifier _authState;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final repository = ref.read(authRepositoryProvider);
    _authState = AuthRefreshNotifier(
      authStateChanges: repository.authStateChanges,
      initialUser: repository.currentUser,
    );
    _router = createAppRouter(
      authState: _authState,
      onSignOut: ref.read(authControllerProvider.notifier).signOut,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        inputDecorationTheme: const InputDecorationTheme(filled: true),
      ),
      routerConfig: _router,
    );
  }
}
