import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/state/view_state.dart';
import 'package:talenta/features/explore/data/datasources/local_explore_data_source.dart';
import 'package:talenta/features/explore/data/repositories/explore_repository_impl.dart';
import 'package:talenta/features/explore/presentation/controllers/explore_controller.dart';

void main() {
  late ExploreController controller;

  setUp(() {
    controller = ExploreController(
      ExploreRepositoryImpl(LocalExploreDataSource()),
    );
  });

  tearDown(() => controller.dispose());

  test('loads items and computes categories and bookmarked count', () async {
    await controller.load();

    expect(controller.status, ViewStatus.loaded);
    expect(controller.filteredItems, isNotEmpty);
    expect(controller.categories.first, 'All');
    expect(controller.bookmarkedCount, 2);
  });

  test('filters items by category and search query', () async {
    await controller.load();

    controller.selectCategory('Design');
    expect(
      controller.filteredItems.every((item) => item.category == 'Design'),
      isTrue,
    );

    controller.updateSearchQuery('material');
    expect(controller.filteredItems.length, 1);
    expect(controller.filteredItems.first.title, contains('Material'));

    controller.updateSearchQuery('nonexistent-xyz');
    expect(controller.filteredItems, isEmpty);

    // Also searches by provider name, skill level, and availability.
    controller.selectCategory('All');
    controller.updateSearchQuery('Ananya');
    expect(controller.filteredItems.length, 1);
    expect(controller.filteredItems.first.title, 'Bridal Floral Mehendi');

    controller.updateSearchQuery('Beginner');
    expect(
      controller.filteredItems.every((item) => item.skillLevel == 'Beginner'),
      isTrue,
    );

    // Multi-word search across provider name + category.
    controller.updateSearchQuery('maya coding');
    expect(controller.filteredItems.length, 1);
    expect(controller.filteredItems.first.title, 'Flutter Clean Architecture');

    // Resetting clears both query and category filter.
    controller.selectCategory('Music');
    expect(controller.filteredItems, isEmpty);
    controller.clearFilters();
    expect(controller.searchQuery, isEmpty);
    expect(controller.selectedCategory, 'All');
    expect(controller.filteredItems, isNotEmpty);
  });

  test('filters by Beginner, Intermediate, and Advanced levels', () async {
    await controller.load();

    controller.selectLevel(SkillLevelFilter.beginner);
    expect(controller.filteredItems, isNotEmpty);
    expect(
      controller.filteredItems.every((i) => i.skillLevel == 'Beginner'),
      isTrue,
    );

    controller.selectLevel(SkillLevelFilter.intermediate);
    expect(controller.filteredItems, isNotEmpty);
    expect(
      controller.filteredItems.every((i) => i.skillLevel == 'Intermediate'),
      isTrue,
    );

    controller.selectLevel(SkillLevelFilter.advanced);
    expect(controller.filteredItems, isNotEmpty);
    expect(
      controller.filteredItems.every((i) => i.skillLevel == 'Advanced'),
      isTrue,
    );

    // Combine category + skill level filter.
    controller.selectCategory('Coding');
    expect(controller.filteredItems.length, 1);
    expect(controller.filteredItems.first.title, 'Flutter Performance Tuning');

    // Clear filters restores all skills.
    controller.clearFilters();
    expect(controller.selectedCategory, 'All');
    expect(controller.selectedLevel, SkillLevelFilter.all);
    expect(controller.filteredItems.length, controller.totalCount);
  });

  test('toggles bookmark status and updates count', () async {
    await controller.load();
    final initialCount = controller.bookmarkedCount;
    final target = controller.filteredItems.firstWhere((i) => !i.isBookmarked);

    controller.toggleBookmark(target.id);
    expect(controller.bookmarkedCount, initialCount + 1);

    controller.toggleBookmark(target.id);
    expect(controller.bookmarkedCount, initialCount);
  });
}
