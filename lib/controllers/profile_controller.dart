import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../repositories/user_profile_repository.dart';

class ProfileController extends ChangeNotifier {
  final UserProfileRepository _repository =
      UserProfileRepository.instance;

  UserProfile? _profile;

  bool _loading = false;

  UserProfile? get profile => _profile;

  bool get isLoading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    _profile = await _repository.getProfile();

    _loading = false;
    notifyListeners();
  }

  Future<void> save({
    required String name,
    String? email,
  }) async {
    final now = DateTime.now();

    final profile = (_profile ??
            UserProfile(
              id: 'local-user',
              name: name,
              email: email,
              createdAt: now,
              updatedAt: now,
            ))
        .copyWith(
      name: name,
      email: email,
      updatedAt: now,
    );

    await _repository.saveOrUpdate(profile);

    _profile = profile;

    notifyListeners();
  }
}