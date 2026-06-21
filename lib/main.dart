import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'core/analytics/analytics_service.dart';
import 'core/analytics/firebase_analytics_service.dart';
import 'core/analytics/no_op_analytics_service.dart';
import 'core/di/injection.dart';
import 'data/sample_data.dart';
import 'features/events/domain/events_repository.dart';
import 'features/todos/data/dto/todo_dto.dart';
import 'features/todos/domain/todo_repository.dart';
import 'firebase_options.dart';
import 'state/workspace_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TodoDtoAdapter());
  await configureDependencies();
  await getIt<TodoRepository>().init(SampleData.seedTodos());

  // Attempt Firebase init. Succeeds when google-services.json /
  // GoogleService-Info.plist are present (run `flutterfire configure`).
  // Falls back to no-op analytics when not configured.
  try {
    await Firebase.initializeApp();
    getIt.registerLazySingleton<AnalyticsService>(
      () => FirebaseAnalyticsService(),
    );
    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (_) {
    // Firebase not configured — analytics and crash reporting are silent no-ops.
    getIt.registerLazySingleton<AnalyticsService>(
      () => NoOpAnalyticsService(),
    );
  }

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
