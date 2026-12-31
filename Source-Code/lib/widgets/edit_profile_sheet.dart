import 'package:material_ui/material_ui.dart';

import '../providers/talenta_provider.dart';

/// Modal bottom sheet for editing Name, Bio, Skills Offered, and Skills Learning.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  final _offeredInputController = TextEditingController();
  final _learningInputController = TextEditingController();

  late List<String> _offered;
  late List<String> _learning;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.provider.currentUserName);
    _bioController = TextEditingController(text: widget.provider.currentUserBio);
    _offered = List<String>.from(widget.provider.skillsOffered);
    _learning = List<String>.from(widget.provider.skillsLearning);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _offeredInputController.dispose();
    _learningInputController.dispose();
    super.dispose();
  }

  void _addSkill(TextEditingController controller, List<String> target) {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    if (!target.any((s) => s.toLowerCase() == value.toLowerCase())) {
      setState(() => target.add(value));
    }
    controller.clear();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _addSkill(_offeredInputController, _offered);
    _addSkill(_learningInputController, _learning);
    await widget.provider.updateProfile(
      name: _nameController.text,
      bio: _bioController.text,
      offered: _offered,
      learning: _learning,
    );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Profile',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('edit_profile_name_field'),
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Enter your name (at least 2 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('edit_profile_bio_field'),
                controller: _bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Bio'),
                validator: (value) {
                  if (value == null || value.trim().length < 5) {
                    return 'Enter a short bio (at least 5 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Skills Offered',
                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _offered
                    .map(
                      (skill) => InputChip(
                        label: Text(skill),
                        onDeleted: () => setState(() => _offered.remove(skill)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('edit_offered_skill_input'),
                      controller: _offeredInputController,
                      decoration: const InputDecoration(
                        hintText: 'Add a skill you offer...',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _addSkill(_offeredInputController, _offered),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const ValueKey('add_offered_skill_button'),
                    onPressed: () => _addSkill(_offeredInputController, _offered),
                    icon: const Icon(Icons.add_rounded),
                    tooltip: 'Add offered skill',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Skills Learning',
                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _learning
                    .map(
                      (skill) => InputChip(
                        label: Text(skill),
                        onDeleted: () => setState(() => _learning.remove(skill)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('edit_learning_skill_input'),
                      controller: _learningInputController,
                      decoration: const InputDecoration(
                        hintText: 'Add a skill you want to learn...',
                        isDense: true,
                      ),
                      onSubmitted: (_) => _addSkill(_learningInputController, _learning),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const ValueKey('add_learning_skill_button'),
                    onPressed: () => _addSkill(_learningInputController, _learning),
                    icon: const Icon(Icons.add_rounded),
                    tooltip: 'Add learning skill',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const ValueKey('save_profile_button'),
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
