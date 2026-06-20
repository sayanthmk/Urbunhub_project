import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/profile_theme.dart';
import '../../state/workspace_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onGoTo});

  /// Navigate to a bottom-nav tab index from quick actions.
  final ValueChanged<int> onGoTo;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final profile = controller.activeProfile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Todos done',
                value: '${controller.doneCount}/${controller.todos.length}',
                bg: t.accentSoft,
                fg: t.accentDark,
                radius: t.cornerRadius,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Progress',
                value: '${controller.progressPercent}%',
                bg: const Color(0xFFEFEFEC),
                fg: Colors.black87,
                radius: t.cornerRadius,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _SectionLabel('This profile'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: t.accentSoft,
                        shape: t.isMonochrome ? BoxShape.rectangle : BoxShape.circle,
                        borderRadius: t.isMonochrome ? BorderRadius.circular(4) : null,
                      ),
                      child: Icon(profile.icon, size: 19, color: t.accentDark),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${profile.name} workspace',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const Text('Local · offline-first',
                            style: TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Data for this profile is fully isolated from your other '
                  'workspaces. Switch profiles to see todos and theme change instantly.',
                  style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _SectionLabel('Quick actions'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onGoTo(1),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add todo'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onGoTo(2),
                icon: const Icon(Icons.public, size: 18),
                label: const Text('View events'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
    required this.radius,
  });

  final String label;
  final String value;
  final Color bg;
  final Color fg;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: fg.withValues(alpha: 0.8))),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54));
  }
}
