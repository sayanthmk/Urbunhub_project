import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/analytics/analytics_service.dart';
import 'core/di/injection.dart';
import 'data/sample_data.dart';
import 'features/events/domain/events_repository.dart';
import 'features/todos/data/dto/todo_dto.dart';
import 'features/todos/domain/todo_repository.dart';
import 'state/workspace_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoDtoAdapter());
  await configureDependencies();
  await getIt<TodoRepository>().init(SampleData.seedTodos());

  // Crashlytics hook — no-op when Firebase is not configured.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // TODO: replace with FirebaseCrashlytics.instance.recordFlutterFatalError(details)
    // once a Firebase project is available and firebase_crashlytics is added.
  };

  runApp(
    ChangeNotifierProvider(
      create: (_) => WorkspaceController(
        getIt<TodoRepository>(),
        getIt<EventsRepository>(),
        getIt<AnalyticsService>(),
      ),
      child: const WorkspaceApp(),
    ),
  );
}
