import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/workspace_profile.dart';
import '../../state/workspace_controller.dart';

Future<void> showProfileSwitcher(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _ProfileSwitcherSheet(),
  );
}

class _ProfileSwitcherSheet extends StatelessWidget {
  const _ProfileSwitcherSheet();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 4),
              child: Text(
                'Switch workspace',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 16),
              child: Text(
                'Todos and theme change instantly',
                style: TextStyle(fontSize: 13, color: Colors.black45),
              ),
            ),
            for (final p in controller.profiles) ...[
              _ProfileRow(
                profile: p,
                selected: p.id == controller.activeProfile.id,
                onTap: () {
                  controller.switchProfile(p.id);
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(milliseconds: 1800),
                        content: Text('Switched to ${p.name}'),
                      ),
                    );
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final WorkspaceProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(profile.cornerRadius + 2);
    return Material(
      color: selected ? profile.accentSoft : const Color(0xFFF7F7F5),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? profile.accent : Colors.black.withValues(alpha: 0.08),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              // accent stripe
              Container(
                width: 4,
                height: 36,
                decoration: BoxDecoration(
                  color: profile.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              // icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: profile.accentSoft,
                  shape: profile.brandStyle == BrandStyle.structured
                      ? BoxShape.rectangle
                      : BoxShape.circle,
                  borderRadius: profile.brandStyle == BrandStyle.structured
                      ? BorderRadius.circular(4)
                      : null,
                ),
                child: Icon(profile.icon, size: 18, color: profile.accentDark),
              ),
              const SizedBox(width: 14),
              // name + description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${profile.name} workspace · isolated data',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
              // active indicator
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: selected
                    ? Container(
                        key: const ValueKey('check'),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: profile.accent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      )
                    : const SizedBox(
                        key: ValueKey('empty'),
                        width: 22,
                        height: 22,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
