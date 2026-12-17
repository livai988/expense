import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier({
    required this.authStateChanges,
    required User? initialUser,
  }) : _user = initialUser {
    _subscribe();
  }

  final Stream<User?> authStateChanges;
  StreamSubscription<User?>? _subscription;
  User? _user;
  Object? _error;
  bool _isResolved = false;
  int _subscriptionGeneration = 0;

  User? get user => _user;
  Object? get error => _error;
  bool get isResolved => _isResolved;

  void retry() {
    _subscriptionGeneration++;
    unawaited(_subscription?.cancel());
    _user = null;
    _error = null;
    _isResolved = false;
    notifyListeners();
    _subscribe();
  }

  void _subscribe() {
    final generation = ++_subscriptionGeneration;
    _subscription = authStateChanges.listen(
      (user) {
        if (generation != _subscriptionGeneration) return;
        _user = user;
        _error = null;
        _isResolved = true;
        notifyListeners();
      },
      onError: (Object error, StackTrace stackTrace) {
        if (generation != _subscriptionGeneration) return;
        _error = error;
        _isResolved = true;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
