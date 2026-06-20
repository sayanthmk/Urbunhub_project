import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'state/workspace_controller.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => WorkspaceController(),
      child: const WorkspaceApp(),
    ),
  );
}
