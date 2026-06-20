import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/di/injection.dart';
import 'state/workspace_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(
    ChangeNotifierProvider(
      create: (_) => WorkspaceController(),
      child: const WorkspaceApp(),
    ),
  );
}
