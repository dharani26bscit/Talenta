import 'package:material_ui/material_ui.dart';

import '../providers/talenta_provider.dart';

/// User profile, appearance settings, and session controls.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.provider});

  final TalentaProvider provider;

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
              Text(
                'Profile',
                style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Your account, skill-sharing activity, and app preferences.',
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  provider.currentUserName,
                                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  provider.currentUserEmail.isNotEmpty
                                      ? provider.currentUserEmail
                                      : 'Demo Session',
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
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
