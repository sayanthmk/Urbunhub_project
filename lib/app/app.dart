import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../state/workspace_controller.dart';

class WorkspaceApp extends StatelessWidget {
  const WorkspaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    return MaterialApp.router(
      title: 'Workspace Engine',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.forProfile(controller.activeProfile),
      routerConfig: appRouter,
    );
  }
}
