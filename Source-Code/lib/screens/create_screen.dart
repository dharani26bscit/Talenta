import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';

/// Dedicated tab for users to offer their own skills (or post a skill request)
/// with Title, Category, and Description.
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

  RequestKind _kind = RequestKind.offering;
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
      final verb = _kind == RequestKind.offering ? 'Skill offer' : 'Skill request';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$verb published to Talenta!')),
      );
      widget.onCreated();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isOffering = _kind == RequestKind.offering;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text(
            isOffering ? 'Offer a Skill' : 'Request a Skill',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            isOffering
                ? 'Share what you know with the community — add a title, category, and description.'
                : 'Describe the skill you need help with so mentors can respond fast.',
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
                      segments: const [
                        ButtonSegment(
                          value: RequestKind.offering,
                          icon: Icon(Icons.volunteer_activism_outlined, size: 18),
                          label: Text('Offer Skill'),
                        ),
                        ButtonSegment(
                          value: RequestKind.seeking,
                          icon: Icon(Icons.help_outline_rounded, size: 18),
                          label: Text('Request Skill'),
                        ),
                      ],
                      selected: {_kind},
                      onSelectionChanged: (values) => setState(() => _kind = values.first),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('create_title_field'),
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Skill Title',
                        hintText: isOffering
                            ? 'e.g., Watercolor sketching & shading basics'
                            : 'e.g., Flutter UI review & animation tips',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 4) {
                          return 'Enter a skill title (at least 4 characters)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<SkillCategory>(
                      key: const ValueKey('create_category_dropdown'),
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: SkillCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Row(
                                children: [
                                  Icon(c.icon, size: 18, color: colors.primary),
                                  const SizedBox(width: 8),
                                  Text(c.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('create_description_field'),
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: isOffering
                            ? 'What will learners gain from your session?'
                            : 'What do you need help with?',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 8) {
                          return 'Add a description (at least 8 characters)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _scheduleController,
                            decoration: const InputDecoration(labelText: 'Availability'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Mode / Place'),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const ValueKey('create_publish_button'),
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.send_rounded),
                      label: Text(isOffering ? 'Publish Skill Offer' : 'Publish Skill Request'),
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
