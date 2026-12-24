import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/state/view_state.dart';
import 'package:talenta/features/home/data/datasources/local_home_data_source.dart';
import 'package:talenta/features/home/data/repositories/home_repository_impl.dart';
import 'package:talenta/features/home/presentation/controllers/home_controller.dart';

void main() {
  late HomeController controller;

  setUp(() {
    controller = HomeController(HomeRepositoryImpl(LocalHomeDataSource()));
  });

  tearDown(() => controller.dispose());

  test('loads community highlights, active mentors, and pulse overview', () async {
    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.highlights, isNotEmpty);
    expect(controller.activeMembers, isNotEmpty);
    expect(controller.overview.activeMembers, greaterThan(0));
  });

  test('toggles like state and updates like count', () async {
    await controller.load();
    final target = controller.highlights.firstWhere((h) => !h.isLiked);
    final initialLikes = target.likes;

    controller.toggleLike(target.id);
    final afterLike = controller.highlights.firstWhere((h) => h.id == target.id);
    expect(afterLike.isLiked, isTrue);
    expect(afterLike.likes, initialLikes + 1);

    controller.toggleLike(target.id);
    final afterUnlike = controller.highlights.firstWhere(
      (h) => h.id == target.id,
    );
    expect(afterUnlike.isLiked, isFalse);
    expect(afterUnlike.likes, initialLikes);
  });
}
