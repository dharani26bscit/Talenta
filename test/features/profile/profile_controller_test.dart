import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/state/view_state.dart';
import 'package:talenta/features/profile/data/datasources/local_profile_data_source.dart';
import 'package:talenta/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:talenta/features/profile/presentation/controllers/profile_controller.dart';

void main() {
  late ProfileController controller;

  setUp(() {
    controller = ProfileController(
      ProfileRepositoryImpl(LocalProfileDataSource()),
    );
  });

  tearDown(() => controller.dispose());

  test('loads profile with demo avatar initials, skills offered, and learning', () async {
    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.profile, isNotNull);
    expect(controller.profile!.initials, 'AM');
    expect(controller.profile!.skillsOffered, isNotEmpty);
    expect(controller.profile!.skillsLearning, isNotEmpty);
    expect(controller.profile!.notificationsEnabled, isTrue);
  });

  test('toggles notifications preference', () async {
    await controller.load();

    await controller.toggleNotifications(false);
    expect(controller.profile!.notificationsEnabled, isFalse);

    await controller.toggleNotifications(true);
    expect(controller.profile!.notificationsEnabled, isTrue);
  });
}
