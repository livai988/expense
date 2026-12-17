import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_page.dart';
import '../../features/home/presentation/home_page.dart';
import 'auth_refresh_notifier.dart';

const _homePath = '/';
const _signInPath = '/sign-in';
const _loadingPath = '/auth-loading';
const _errorPath = '/auth-error';

GoRouter createAppRouter({
  required AuthRepository authRepository,
  required AuthRefreshNotifier authState,
}) {
  return GoRouter(
    initialLocation: _homePath,
    refreshListenable: authState,
    redirect: (context, state) {
      final location = state.matchedLocation;

      if (authState.error != null) {
        if (location == _errorPath) return null;
        return Uri(
          path: _errorPath,
          queryParameters: {'from': _requestedLocation(state)},
        ).toString();
      }

      if (!authState.isResolved) {
        if (location == _loadingPath) return null;
        return Uri(
          path: _loadingPath,
          queryParameters: {'from': _requestedLocation(state)},
        ).toString();
      }

      if (authState.user != null) {
        if (location == _signInPath ||
            location == _loadingPath ||
            location == _errorPath) {
          return _requestedLocation(state);
        }
        return null;
      }

      if (location == _signInPath) return null;

      return Uri(
        path: _signInPath,
        queryParameters: {'from': _requestedLocation(state)},
      ).toString();
    },
    routes: [
      GoRoute(
        path: _homePath,
        name: 'home',
        builder: (context, state) {
          final user = authState.user;
          if (user == null) return const _AuthLoadingPage();
          return HomePage(user: user, onSignOut: authRepository.signOut);
        },
      ),
      GoRoute(
        path: _signInPath,
        name: 'signIn',
        builder: (context, state) => AuthPage(authRepository: authRepository),
      ),
      GoRoute(
        path: _loadingPath,
        builder: (context, state) => const _AuthLoadingPage(),
      ),
      GoRoute(
        path: _errorPath,
        builder: (context, state) =>
            _AuthErrorPage(error: authState.error, onRetry: authState.retry),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          state.error?.toString() ?? 'Cette page est introuvable.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

String _requestedLocation(GoRouterState state) {
  final requested = state.uri.queryParameters['from'] ?? state.uri.toString();
  final uri = Uri.tryParse(requested);
  if (uri == null ||
      !uri.hasAbsolutePath ||
      uri.hasAuthority ||
      !uri.path.startsWith('/') ||
      uri.path == _signInPath ||
      uri.path == _loadingPath ||
      uri.path == _errorPath) {
    return _homePath;
  }
  return requested;
}

class _AuthLoadingPage extends StatelessWidget {
  const _AuthLoadingPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _AuthErrorPage extends StatelessWidget {
  const _AuthErrorPage({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Impossible de vérifier la session.'),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
              ],
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
            ],
          ),
        ),
      ),
    );
  }
}
