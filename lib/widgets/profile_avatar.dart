import 'package:flutter/material.dart';

import '../core/theme/profile_theme.dart';
import '../models/workspace_profile.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    required this.onTap,
  });

  final WorkspaceProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<ProfileTheme>()!;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: t.accentSoft,
          shape: t.isMonochrome ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: t.isMonochrome ? BorderRadius.circular(4) : null,
          border: Border.all(color: t.accent, width: 1.5),
        ),
        child: Icon(profile.icon, size: 20, color: t.accentDark),
      ),
    );
  }
}
