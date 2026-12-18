import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../auth/domain/models/app_user.dart';

class ProfileRepository {
  ProfileRepository({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  }) : this._(firebaseAuth, firestore);

  ProfileRepository._(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return _fromFirestore(uid, data);
    });
  }

  Future<void> upsertUser(User user) async {
    final reference = _users.doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final profileData = <String, dynamic>{
        'email': user.email,
        'displayName': user.displayName ?? _displayName(user),
        'photoUrl': user.photoURL,
        'isAnonymous': user.isAnonymous,
        'lastLoginAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (snapshot.exists) {
        transaction.update(reference, profileData);
        return;
      }

      transaction.set(reference, {
        ...profileData,
        'currencyCode': 'EUR',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }

    final email = user.email;
    if (email == null) {
      throw FirebaseAuthException(code: 'operation-not-allowed');
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  AppUser _fromFirestore(String uid, Map<String, dynamic> data) {
    final createdAt = _asDateTime(data['createdAt']);
    if (createdAt == null) {
      throw const FormatException(
        'Le profil utilisateur ne contient pas createdAt.',
      );
    }

    return AppUser(
      uid: uid,
      email: data['email'] as String?,
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      isAnonymous: data['isAnonymous'] as bool? ?? false,
      currencyCode: data['currencyCode'] as String? ?? 'EUR',
      createdAt: createdAt,
      lastLoginAt: _asDateTime(data['lastLoginAt']),
      updatedAt: _asDateTime(data['updatedAt']),
    );
  }

  DateTime? _asDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  String _displayName(User user) {
    if (user.isAnonymous) return 'Compte invité';
    final email = user.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Utilisateur';
  }
}
