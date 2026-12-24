/// Broad community skill category used across Explorer, profiles, and requests.
class SkillCategory {
  const SkillCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String description;
  final String iconName;
  final int memberCount;
}

/// Specific skill belonging to a [SkillCategory].
class SkillItem {
  const SkillItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.levelLabel,
    required this.learnerCount,
  });

  final String id;
  final String categoryId;
  final String name;
  final String levelLabel;
  final int learnerCount;
}
