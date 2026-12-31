import 'package:material_ui/material_ui.dart';

import '../models/skill_request.dart';
import '../providers/talenta_provider.dart';
import '../screens/skill_details_screen.dart';

/// Modal bottom sheet form for sending a Request to Learn with a message
/// and preferred learning method.
class RequestLearnSheet extends StatefulWidget {
  const RequestLearnSheet({
    super.key,
    required this.provider,
    required this.request,
    required this.initialOption,
  });

  final TalentaProvider provider;
  final SkillRequest request;
  final LearningOption initialOption;

  @override
  State<RequestLearnSheet> createState() => _RequestLearnSheetState();
}

class _RequestLearnSheetState extends State<RequestLearnSheet> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  late LearningOption _selectedMethod;

  @override
  void initState() {
    super.initState();
    _selectedMethod = widget.initialOption;
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final msg = _messageController.text.trim();
    await widget.provider.postUpdate(
      requestId: widget.request.id,
      authorName: widget.provider.currentUserName,
      message: 'Request to Learn (${_selectedMethod.label}): $msg',
    );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Learning request sent via ${_selectedMethod.label}!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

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
                'Request to Learn',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Send a message to ${widget.request.mentorName} for "${widget.request.title}".',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(
                'Preferred Learning Method',
                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: LearningOption.values.map((option) {
                  return ChoiceChip(
                    avatar: Icon(option.icon, size: 16),
                    label: Text(option.label),
                    selected: _selectedMethod == option,
                    onSelected: (_) => setState(() => _selectedMethod = option),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('request_learn_message_field'),
                controller: _messageController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Your Message',
                  hintText: 'Share your learning goal, questions, or preferred time...',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 5) {
                    return 'Please enter a short message (at least 5 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                key: const ValueKey('submit_request_learn_button'),
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                icon: const Icon(Icons.send_rounded),
                label: const Text('Send Request to Learn'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
