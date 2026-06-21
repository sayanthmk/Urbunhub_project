import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/workspace_profile.dart';
import '../../state/workspace_controller.dart';

Future<void> showProfileSwitcher(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Switch workspace',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.6,
              children: [
                for (final p in controller.profiles)
                  _ProfileCard(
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
                            duration: const Duration(milliseconds: 1500),
                            // content: Text('profile_swapped → ${p.id} (analytics logged)'),
                            content: Text('profile_swapped → ${p.id} '),
                          ),
                        );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final WorkspaceProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(profile.cornerRadius);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? profile.accentSoft : const Color(0xFFF7F7F5),
          borderRadius: radius,
          border: Border.all(
            color: selected ? profile.accent : Colors.black12,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(profile.icon, size: 20, color: profile.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                profile.name,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            if (selected)
              Icon(Icons.check, size: 16, color: profile.accentDark),
          ],
        ),
      ),
    );
  }
}
