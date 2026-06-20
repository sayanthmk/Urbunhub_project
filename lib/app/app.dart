import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../features/shell/home_shell.dart';
import '../state/workspace_controller.dart';

class WorkspaceApp extends StatelessWidget {
  const WorkspaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watching the controller here means switching profile rebuilds the whole
    // MaterialApp with a freshly themed ThemeData — the dynamic branding.
    final controller = context.watch<WorkspaceController>();
    return MaterialApp(
      title: 'Workspace Engine',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forProfile(controller.activeProfile),
      home: const HomeShell(),
    );
  }
}
