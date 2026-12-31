import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';

/// Modal form for users to request a skill they want to learn from others.
class NewRequestSheet extends StatefulWidget {
  const NewRequestSheet({super.key, required this.provider});

  final TalentaProvider provider;

  @override
  State<NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<NewRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _nameController;
  final _locationController = TextEditingController(text: 'Online / Campus');
  final _scheduleController = TextEditingController(text: 'Flexible this week');

  RequestKind _kind = RequestKind.seeking;
  SkillCategory _category = SkillCategory.technology;
  RequestUrgency _urgency = RequestUrgency.normal;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.provider.currentUserName.isNotEmpty
          ? widget.provider.currentUserName
          : AppConstants.defaultMemberName,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _nameController.dispose();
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
      requesterName: _nameController.text,
      locationOrMode: _locationController.text,
      preferredSchedule: _scheduleController.text,
    );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Skill request posted to Talenta!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final colors = Theme.of(context).colorScheme;
    final isSeeking = _kind == RequestKind.seeking;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isSeeking ? 'Request a Skill to Learn' : 'Offer a Skill',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                isSeeking
                    ? 'Tell the community what you want to learn so mentors can respond.'
                    : 'Share a skill you can teach with the community.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<RequestKind>(
                segments: RequestKind.values
                    .map((k) => ButtonSegment(value: k, label: Text(k.label)))
                    .toList(),
                selected: {_kind},
                onSelectionChanged: (values) => setState(() => _kind = values.first),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('request_skill_title_field'),
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: isSeeking ? 'Skill You Want to Learn' : 'Skill Title',
                  hintText: 'e.g., Python data visualization or Guitar chords',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 4) {
                    return 'Enter a skill name (at least 4 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('request_skill_description_field'),
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: isSeeking ? 'What You Want to Learn' : 'Details & Goal',
                  hintText: 'Describe your current level and what you want to achieve...',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 8) {
                    return 'Add a brief description so mentors can respond faster';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<SkillCategory>(
                      key: const ValueKey('request_skill_category_dropdown'),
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
                      decoration: const InputDecoration(labelText: 'Urgency'),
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Your Name'),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('submit_new_request_button'),
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  icon: const Icon(Icons.send_rounded),
                  label: Text(isSeeking ? 'Submit Skill Request' : 'Publish Skill Offer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
