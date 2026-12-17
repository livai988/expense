import 'package:flutter/foundation.dart';

@immutable
class ProfileViewData {
  const ProfileViewData({
    required this.displayName,
    required this.isAnonymous,
    this.email,
    this.photoUrl,
    this.memberSince,
  });

  final String displayName;
  final String? email;
  final String? photoUrl;
  final bool isAnonymous;
  final DateTime? memberSince;
}
