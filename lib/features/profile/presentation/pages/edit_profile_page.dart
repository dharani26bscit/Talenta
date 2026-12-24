import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/data/demo_data.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/user_profile.dart';
import '../controllers/profile_controller.dart';

/// Full-screen editor for updating name, role, bio, skills offered, and
/// skills learning with immediate UI updates and local persistence.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.profile,
    required this.controller,
  });

  final UserProfile profile;
  final ProfileController controller;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _bioController;
  late final TextEditingController _offeredInputController;
  late final TextEditingController _learningInputController;

  late List<String> _skillsOffered;
  late List<String> _skillsLearning;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _roleController = TextEditingController(text: widget.profile.role);
    _bioController = TextEditingController(text: widget.profile.bio);
    _offeredInputController = TextEditingController();
    _learningInputController = TextEditingController();
    _skillsOffered = List<String>.of(widget.profile.skillsOffered);
    _skillsLearning = List<String>.of(widget.profile.skillsLearning);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _bioController.dispose();
    _offeredInputController.dispose();
    _learningInputController.dispose();
    super.dispose();
  }

  String get _liveInitials {
    final parts = _nameController.text.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _addSkill(List<String> list, TextEditingController input, [String? raw]) {
    final value = (raw ?? input.text).trim();
    if (value.isEmpty) return;
    final exists = list.any((s) => s.toLowerCase() == value.toLowerCase());
    if (exists) {
      if (raw == null) input.clear();
      return;
    }
    setState(() {
      list.add(value);
      if (raw == null) input.clear();
    });
  }

  void _removeSkill(List<String> list, String skill) {
    setState(() => list.remove(skill));
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Also include any unsubmitted text typed into the skill inputs.
    final nextOffered = List<String>.of(_skillsOffered);
    final pendingOffered = _offeredInputController.text.trim();
    if (pendingOffered.isNotEmpty &&
        !nextOffered.any(
          (s) => s.toLowerCase() == pendingOffered.toLowerCase(),
        )) {
      nextOffered.add(pendingOffered);
    }

    final nextLearning = List<String>.of(_skillsLearning);
    final pendingLearning = _learningInputController.text.trim();
    if (pendingLearning.isNotEmpty &&
        !nextLearning.any(
          (s) => s.toLowerCase() == pendingLearning.toLowerCase(),
        )) {
      nextLearning.add(pendingLearning);
    }

    widget.controller.updateProfile(
      name: _nameController.text.trim(),
      role: _roleController.text.trim(),
      bio: _bioController.text.trim(),
      skillsOffered: nextOffered,
      skillsLearning: nextLearning,
    );

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF0F766E),
          content: Text('Profile updated and saved locally'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final suggestions = DemoData.categories.map((c) => c.name).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            Center(
              child: Column(
                children: [
                  AppAvatar(
                    initials: _liveInitials,
                    radius: 36,
                    showGradientRing: true,
                    isVerified: widget.profile.isVerified,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Demo Avatar',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Basic Info', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _nameController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _roleController,
                      decoration: const InputDecoration(
                        labelText: 'Role',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your role';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Bio',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SkillsEditorCard(
              title: 'Skills Offered',
              subtitle: 'Skills you can teach or share with others',
              skills: _skillsOffered,
              inputController: _offeredInputController,
              accent: AppColors.primaryBlue,
              suggestions: suggestions,
              onAdd: () => _addSkill(_skillsOffered, _offeredInputController),
              onAddSuggested: (skill) =>
                  _addSkill(_skillsOffered, _offeredInputController, skill),
              onRemove: (skill) => _removeSkill(_skillsOffered, skill),
            ),
            const SizedBox(height: AppSpacing.md),
            _SkillsEditorCard(
              title: 'Skills Learning',
              subtitle: 'Skills you want to explore next',
              skills: _skillsLearning,
              inputController: _learningInputController,
              accent: AppColors.secondaryPurple,
              suggestions: suggestions,
              onAdd: () => _addSkill(_skillsLearning, _learningInputController),
              onAddSuggested: (skill) =>
                  _addSkill(_skillsLearning, _learningInputController, skill),
              onRemove: (skill) => _removeSkill(_skillsLearning, skill),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm + 4,
            AppSpacing.md,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.check_rounded, size: 20),
              label: const Text('Save Changes'),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkillsEditorCard extends StatelessWidget {
  const _SkillsEditorCard({
    required this.title,
    required this.subtitle,
    required this.skills,
    required this.inputController,
    required this.accent,
    required this.suggestions,
    required this.onAdd,
    required this.onAddSuggested,
    required this.onRemove,
  });

  final String title;
  final String subtitle;
  final List<String> skills;
  final TextEditingController inputController;
  final Color accent;
  final List<String> suggestions;
  final VoidCallback onAdd;
  final ValueChanged<String> onAddSuggested;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final availableSuggestions = suggestions
        .where(
          (item) => !skills.any((s) => s.toLowerCase() == item.toLowerCase()),
        )
        .toList(growable: false);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            if (skills.isNotEmpty) ...[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final skill in skills)
                    InputChip(
                      label: Text(
                        skill,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      backgroundColor: accent.withValues(
                        alpha: isDark ? 0.22 : 0.1,
                      ),
                      side: BorderSide(color: accent.withValues(alpha: 0.35)),
                      deleteIconColor: accent,
                      onDeleted: () => onRemove(skill),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inputController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onAdd(),
                    decoration: const InputDecoration(hintText: 'Add a skill...'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.tonal(onPressed: onAdd, child: const Text('Add')),
              ],
            ),
            if (availableSuggestions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm + 4),
              Wrap(
                spacing: AppSpacing.xs + 2,
                runSpacing: AppSpacing.xs + 2,
                children: [
                  for (final suggestion in availableSuggestions.take(4))
                    ActionChip(
                      label: Text(
                        '+ $suggestion',
                        style: theme.textTheme.labelSmall,
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onAddSuggested(suggestion),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
