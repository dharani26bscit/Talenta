import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';

/// Dedicated tab for creating an organized skill-sharing request or offer.
class CreateScreen extends StatefulWidget {
  const CreateScreen({
    super.key,
    required this.provider,
    required this.onCreated,
  });

  final TalentaProvider provider;
  final VoidCallback onCreated;

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController(text: 'Online / Campus');
  final _scheduleController = TextEditingController(text: 'Flexible this week');

  RequestKind _kind = RequestKind.seeking;
  SkillCategory _category = SkillCategory.technology;
  RequestUrgency _urgency = RequestUrgency.normal;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _scheduleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.provider.addRequest(
      title: _titleController.text,
      description: _descriptionController.text,
      category: _category,
      kind: _kind,
      urgency: _urgency,
      requesterName: widget.provider.currentUserName,
      locationOrMode: _locationController.text,
      preferredSchedule: _scheduleController.text,
    );
    _titleController.clear();
    _descriptionController.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Published to Talenta requests!')),
      );
      widget.onCreated();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text(
            'Create Post',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Post a clear skill request or offer so members can respond fast.',
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<RequestKind>(
                      segments: RequestKind.values
                          .map((k) => ButtonSegment(value: k, label: Text(k.label)))
                          .toList(),
                      selected: {_kind},
                      onSelectionChanged: (values) => setState(() => _kind = values.first),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Skill or Topic Title',
                        hintText: 'e.g., Flutter UI review & animation tips',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 4) {
                          return 'Enter a short title (at least 4 characters)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Details & Goal',
                        hintText: 'What do you need help with or want to share?',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 8) {
                          return 'Add a brief description so members can respond faster';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<SkillCategory>(
                            initialValue: _category,
                            decoration: const InputDecoration(labelText: 'Category'),
                            items: SkillCategory.values
                                .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _category = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<RequestUrgency>(
                            initialValue: _urgency,
                            decoration: const InputDecoration(labelText: 'Priority'),
                            items: RequestUrgency.values
                                .map((u) => DropdownMenuItem(value: u, child: Text(u.label)))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _urgency = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _scheduleController,
                            decoration: const InputDecoration(labelText: 'Preferred Time'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _locationController,
                            decoration: const InputDecoration(labelText: 'Mode / Place'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Publish to Community'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
