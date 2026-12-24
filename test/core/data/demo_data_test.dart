import 'package:flutter_test/flutter_test.dart';
import 'package:talenta/core/data/demo_data.dart';
import 'package:talenta/features/requests/domain/entities/community_request.dart';

void main() {
  test('users, categories, and skills have unique IDs', () {
    expect(
      DemoData.users.map((u) => u.id).toSet().length,
      DemoData.users.length,
    );
    expect(
      DemoData.categories.map((c) => c.id).toSet().length,
      DemoData.categories.length,
    );
    expect(
      DemoData.skills.map((s) => s.id).toSet().length,
      DemoData.skills.length,
    );
  });

  test('every skill links to a valid skill category', () {
    final categoryIds = DemoData.categories.map((c) => c.id).toSet();
    for (final skill in DemoData.skills) {
      expect(categoryIds.contains(skill.categoryId), isTrue);
    }
    expect(DemoData.skillsForCategory('cat_eng'), isNotEmpty);
  });

  test('feature projections use the exact same users and categories', () {
    final userNames = DemoData.users.map((u) => u.name).toSet();
    final categoryNames = DemoData.categories.map((c) => c.name).toSet();

    for (final highlight in DemoData.buildHighlights()) {
      expect(userNames.contains(highlight.authorName), isTrue);
      expect(categoryNames.contains(highlight.tag), isTrue);
    }

    for (final item in DemoData.buildExploreItems()) {
      expect(userNames.contains(item.author), isTrue);
      expect(categoryNames.contains(item.category), isTrue);
    }

    final requests = DemoData.buildRequests();
    for (final request in requests) {
      expect(userNames.contains(request.senderName), isTrue);
    }
    expect(
      requests.where((r) => r.status == RequestStatus.pending).length,
      3,
    );
    expect(
      requests.where((r) => r.status == RequestStatus.accepted).length,
      1,
    );
    expect(
      requests.where((r) => r.status == RequestStatus.declined).length,
      1,
    );
  });
}
