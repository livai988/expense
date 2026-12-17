import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/data/auth_repository.dart';
import 'router/app_router.dart';
import 'router/auth_refresh_notifier.dart';

class ExpenseApp extends StatefulWidget {
  const ExpenseApp({super.key});

  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> {
  final AuthRepository _authRepository = AuthRepository();
  late final AuthRefreshNotifier _authState = AuthRefreshNotifier(
    authStateChanges: _authRepository.authStateChanges,
    initialUser: _authRepository.currentUser,
  );
  late final GoRouter _router = createAppRouter(
    authRepository: _authRepository,
    authState: _authState,
  );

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
