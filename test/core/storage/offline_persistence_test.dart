import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talenta/core/storage/in_memory_local_storage.dart';
import 'package:talenta/core/theme/theme_controller.dart';
import 'package:talenta/features/explore/data/datasources/local_explore_data_source.dart';
import 'package:talenta/features/explore/data/repositories/explore_repository_impl.dart';
import 'package:talenta/features/explore/presentation/controllers/explore_controller.dart';
import 'package:talenta/features/home/data/datasources/local_home_data_source.dart';
import 'package:talenta/features/home/data/repositories/home_repository_impl.dart';
import 'package:talenta/features/home/presentation/controllers/home_controller.dart';
import 'package:talenta/features/profile/data/datasources/local_profile_data_source.dart';
import 'package:talenta/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:talenta/features/profile/presentation/controllers/profile_controller.dart';
import 'package:talenta/features/requests/data/datasources/local_requests_data_source.dart';
import 'package:talenta/features/requests/data/repositories/requests_repository_impl.dart';
import 'package:talenta/features/requests/domain/entities/community_request.dart';
import 'package:talenta/features/requests/presentation/controllers/requests_controller.dart';

void main() {
  test('persists theme mode across controller restarts', () async {
    final storage = InMemoryLocalStorage();

    final first = ThemeController(storage: storage);
    first.setThemeMode(ThemeMode.dark);
    await Future<void>.delayed(Duration.zero);

    final second = ThemeController(storage: storage);
    await second.load();
    expect(second.themeMode, ThemeMode.dark);

    first.dispose();
    second.dispose();
  });

  test('persists Explorer favorites across reloads', () async {
    final storage = InMemoryLocalStorage();

    final first = ExploreController(
      ExploreRepositoryImpl(LocalExploreDataSource(storage: storage)),
    );
    await first.load();
    final target = first.filteredItems.firstWhere((item) => !item.isBookmarked);
    first.toggleBookmark(target.id);
    await Future<void>.delayed(Duration.zero);

    final second = ExploreController(
      ExploreRepositoryImpl(LocalExploreDataSource(storage: storage)),
    );
    await second.load();
    final reloaded = second.filteredItems.firstWhere((i) => i.id == target.id);
    expect(reloaded.isBookmarked, isTrue);

    first.dispose();
    second.dispose();
  });

  test('persists Home discussion likes across reloads', () async {
    final storage = InMemoryLocalStorage();

    final first = HomeController(
      HomeRepositoryImpl(LocalHomeDataSource(storage: storage)),
    );
    await first.load();
    final target = first.highlights.firstWhere((item) => !item.isLiked);
    final initialLikes = target.likes;
    first.toggleLike(target.id);
    await Future<void>.delayed(Duration.zero);

    final second = HomeController(
      HomeRepositoryImpl(LocalHomeDataSource(storage: storage)),
    );
    await second.load();
    final reloaded = second.highlights.firstWhere((i) => i.id == target.id);
    expect(reloaded.isLiked, isTrue);
    expect(reloaded.likes, initialLikes + 1);

    first.dispose();
    second.dispose();
  });

  test('persists created and transitioned skill requests across reloads', () async {
    final storage = InMemoryLocalStorage();

    final first = RequestsController(
      RequestsRepositoryImpl(LocalRequestsDataSource(storage: storage)),
    );
    await first.load();
    final pendingItems = first.filteredRequests
        .where((r) => r.status == RequestStatus.pending)
        .toList();
    await first.acceptRequest(pendingItems[0].id);
    await first.completeRequest(pendingItems[0].id);
    await first.rejectRequest(pendingItems[1].id);
    await first.createRequest(
      skillName: 'Flutter Clean Architecture',
      type: RequestType.collaboration,
      message: 'Let us pair on an offline-first demo.',
      senderName: 'Alex Morgan',
      senderRole: 'Senior Mobile Engineer',
    );

    final second = RequestsController(
      RequestsRepositoryImpl(LocalRequestsDataSource(storage: storage)),
    );
    await second.load();
    expect(
      second.filteredRequests
          .firstWhere((r) => r.id == pendingItems[0].id)
          .status,
      RequestStatus.completed,
    );
    expect(
      second.filteredRequests
          .firstWhere((r) => r.id == pendingItems[1].id)
          .status,
      RequestStatus.rejected,
    );
    final savedRequest = second.filteredRequests.firstWhere(
      (r) => r.message == 'Let us pair on an offline-first demo.',
    );
    expect(savedRequest.skillName, 'Flutter Clean Architecture');
    expect(savedRequest.providerName, 'Alex Morgan');
    expect(
      second.hasPendingRequest(
        skillName: 'Flutter Clean Architecture',
        providerName: 'Alex Morgan',
      ),
      isTrue,
    );

    first.dispose();
    second.dispose();
  });

  test('persists profile edits and notifications preference', () async {
    final storage = InMemoryLocalStorage();

    final first = ProfileController(
      ProfileRepositoryImpl(LocalProfileDataSource(storage: storage)),
    );
    await first.load();
    await first.toggleNotifications(false);
    await first.updateProfile(
      name: 'Alex M.',
      role: 'Principal Mobile Engineer',
      bio: 'Shipping resilient offline-first Flutter apps.',
      skillsOffered: ['Coding', 'Design', 'Mentorship'],
      skillsLearning: ['Music', 'Photography'],
    );

    final second = ProfileController(
      ProfileRepositoryImpl(LocalProfileDataSource(storage: storage)),
    );
    await second.load();
    expect(second.profile!.name, 'Alex M.');
    expect(second.profile!.role, 'Principal Mobile Engineer');
    expect(
      second.profile!.bio,
      'Shipping resilient offline-first Flutter apps.',
    );
    expect(second.profile!.skillsOffered, ['Coding', 'Design', 'Mentorship']);
    expect(second.profile!.skillsLearning, ['Music', 'Photography']);
    expect(second.profile!.notificationsEnabled, isFalse);

    first.dispose();
    second.dispose();
  });
}
