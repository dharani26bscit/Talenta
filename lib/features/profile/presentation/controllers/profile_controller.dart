import 'package:material_ui/material_ui.dart';

import '../../../../core/state/view_state.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

/// Manages profile loading and user preference toggles.
class ProfileController extends ChangeNotifier {
  ProfileController(this._repository);

  final ProfileRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  UserProfile? _profile;
  String? _errorMessage;

  ViewStatus get status => _status;
  UserProfile? get profile => _profile;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.getProfile();
      _status = ViewStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> toggleNotifications(bool enabled) async {
    final current = _profile;
    if (current == null || current.notificationsEnabled == enabled) return;

    await _repository.setNotificationsEnabled(enabled);
    _profile = current.copyWith(notificationsEnabled: enabled);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String role,
    required String bio,
    List<String>? skillsOffered,
    List<String>? skillsLearning,
  }) async {
    final current = _profile;
    if (current == null) return;

    final nextOffered = skillsOffered != null
        ? List<String>.unmodifiable(skillsOffered)
        : current.skillsOffered;
    final nextLearning = skillsLearning != null
        ? List<String>.unmodifiable(skillsLearning)
        : current.skillsLearning;

    // Update UI immediately, then persist to local storage.
    _profile = current.copyWith(
      name: name.trim(),
      role: role.trim(),
      bio: bio.trim(),
      skillsOffered: nextOffered,
      skillsLearning: nextLearning,
    );
    notifyListeners();

    try {
      await _repository.updateProfile(
        name: name.trim(),
        role: role.trim(),
        bio: bio.trim(),
        skillsOffered: nextOffered,
        skillsLearning: nextLearning,
      );
    } catch (_) {
      _profile = current;
      notifyListeners();
      rethrow;
    }
  }
}
