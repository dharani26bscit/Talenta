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

  test('loads categories, featured skills, recommended people, and feed', () async {
    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.categories, isNotEmpty);
    expect(controller.featuredSkills, isNotEmpty);
    expect(controller.recommendedPeople, isNotEmpty);
    expect(controller.highlights, isNotEmpty);
    expect(controller.overview.activeMembers, greaterThan(0));
  });

  test('filters categories, skills, and people from Home search query', () async {
    await controller.load();

    controller.updateSearchQuery('design');
    expect(
      controller.filteredCategories.any((c) => c.name == 'Design'),
      isTrue,
    );
    expect(controller.filteredFeaturedSkills, isNotEmpty);
    expect(controller.filteredRecommendedPeople, isNotEmpty);

    controller.updateSearchQuery('zz-no-match-zz');
    expect(controller.filteredCategories, isEmpty);
    expect(controller.filteredFeaturedSkills, isEmpty);
    expect(controller.filteredRecommendedPeople, isEmpty);
  });

  test('selects category to filter skills, people, and discussions', () async {
    await controller.load();

    controller.selectCategory('cat_mehendi');
    expect(controller.selectedCategory?.name, 'Mehendi');
    expect(
      controller.filteredFeaturedSkills.every((s) => s.categoryName == 'Mehendi'),
      isTrue,
    );
    expect(controller.filteredRecommendedPeople, isNotEmpty);
    expect(
      controller.filteredHighlights.every((h) => h.tag == 'Mehendi'),
      isTrue,
    );

    // Selecting the same category toggles it off back to all.
    controller.selectCategory('cat_mehendi');
    expect(controller.selectedCategoryId, isNull);
    expect(
      controller.filteredFeaturedSkills.length,
      controller.featuredSkills.length,
    );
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
