import 'package:material_ui/material_ui.dart';

import '../providers/talenta_provider.dart';

/// User profile page displaying profile photo placeholder, name, bio,
/// skills offered, skills learning, activity stats, and app preferences.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.provider});

  final TalentaProvider provider;

  Future<void> _openEditProfile(BuildContext context) async {
    final nameCtrl = TextEditingController(text: provider.currentUserName);
    final bioCtrl = TextEditingController(text: provider.currentUserBio);
    final offeredCtrl = TextEditingController(text: provider.skillsOffered.join(', '));
    final learningCtrl = TextEditingController(text: provider.skillsLearning.join(', '));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Edit Profile',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bioCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Bio'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: offeredCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Skills Offered (comma-separated)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: learningCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Skills Learning (comma-separated)',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    await provider.updateProfile(
                      name: nameCtrl.text,
                      bio: bioCtrl.text,
                      offered: offeredCtrl.text.split(','),
                      learning: learningCtrl.text.split(','),
                    );
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save Profile'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final initial = provider.currentUserName.isNotEmpty
            ? provider.currentUserName.substring(0, 1).toUpperCase()
            : 'T';

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Profile',
                    style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  FilledButton.tonalIcon(
                    key: const ValueKey('edit_profile_button'),
                    onPressed: () => _openEditProfile(context),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Profile Photo Placeholder + Name + Bio card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            key: const ValueKey('profile_photo_placeholder'),
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [colors.primary, colors.secondary, colors.tertiary],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: colors.primary.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: colors.outlineVariant),
                            ),
                            child: Icon(Icons.camera_alt_outlined, size: 16, color: colors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        provider.currentUserName,
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        provider.currentUserEmail.isNotEmpty
                            ? provider.currentUserEmail
                            : 'Demo Session',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        provider.currentUserBio,
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniStat(label: 'Pending', value: '${provider.openCount}'),
                          ),
                          Expanded(
                            child: _MiniStat(label: 'Accepted', value: '${provider.inProgressCount}'),
                          ),
                          Expanded(
                            child: _MiniStat(label: 'Completed', value: '${provider.completedCount}'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Skills Offered card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.volunteer_activism_outlined, size: 18, color: colors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Skills Offered',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (provider.skillsOffered.isEmpty)
                        Text(
                          'No offered skills added yet.',
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: provider.skillsOffered
                              .map(
                                (skill) => Chip(
                                  label: Text(skill),
                                  backgroundColor: colors.primaryContainer.withValues(alpha: 0.55),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Skills Learning card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.school_outlined, size: 18, color: colors.tertiary),
                          const SizedBox(width: 8),
                          Text(
                            'Skills Learning',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (provider.skillsLearning.isEmpty)
                        Text(
                          'No learning goals added yet.',
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: provider.skillsLearning
                              .map(
                                (skill) => Chip(
                                  label: Text(skill),
                                  backgroundColor: colors.tertiaryContainer.withValues(alpha: 0.55),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Appearance card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appearance',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('System')),
                          ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                        ],
                        selected: {provider.themeMode},
                        onSelectionChanged: (modes) => provider.setThemeMode(modes.first),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.refresh_rounded, color: colors.primary),
                      title: const Text('Reset Demo Data'),
                      subtitle: const Text('Restore initial skill-sharing requests'),
                      onTap: () async {
                        await provider.resetDemoData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Demo skill requests restored')),
                          );
                        }
                      },
                    ),
                    Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.4)),
                    ListTile(
                      leading: Icon(Icons.logout_rounded, color: colors.error),
                      title: Text(
                        'Sign Out',
                        style: TextStyle(color: colors.error, fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text('Return to Login / Sign Up screen'),
                      onTap: provider.logout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
