import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

/// The profile shared by every screen, stored in the Firestore document
/// profiles/demo (demo: one profile, no user accounts yet). With accounts
/// this becomes users/{uid} with the same methods.
class ProfileRepository extends ChangeNotifier {
  ProfileRepository._() {
    _subscription = _doc.snapshots().listen(_onSnapshot, onError: _onError);
  }

  static final ProfileRepository instance = ProfileRepository._();

  final _doc = FirebaseFirestore.instance.collection('profiles').doc('demo');
  late final StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>
  _subscription;

  UserProfile _profile = UserProfile.example;

  UserProfile get profile => _profile;

  void _onSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) {
      // First run against a fresh database: save the example profile
      // once the server confirms there is none yet.
      if (!snapshot.metadata.isFromCache) _doc.set(_profile.toMap());
      return;
    }
    _profile = UserProfile.fromMap(data);
    notifyListeners();
  }

  void _onError(Object error) => debugPrint('Profile not loaded: $error');

  void update(UserProfile profile) {
    _profile = profile;
    notifyListeners();
    _doc.set(profile.toMap());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
