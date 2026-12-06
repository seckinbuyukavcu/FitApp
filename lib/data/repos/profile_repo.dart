import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

/// In-memory profile shared by every screen (same idea as the other
/// repositories). Later this is swapped for a Firestore version that reads
/// and writes users/{uid} with the same methods.
class ProfileRepository extends ChangeNotifier {
  ProfileRepository._();

  static final ProfileRepository instance = ProfileRepository._();

  UserProfile _profile = UserProfile.example;

  UserProfile get profile => _profile;

  void update(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }
}
