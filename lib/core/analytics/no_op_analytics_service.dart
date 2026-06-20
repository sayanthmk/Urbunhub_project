import 'package:injectable/injectable.dart';

import 'analytics_service.dart';

// TODO: Replace with FirebaseAnalyticsService once a Firebase project is
// configured. Run `flutterfire configure`, add firebase_core +
// firebase_analytics + firebase_crashlytics to pubspec, then register the
// real impl here and remove this stub.
@LazySingleton(as: AnalyticsService)
class NoOpAnalyticsService implements AnalyticsService {
  @override
  Future<void> logProfileSwapped(String profileId) async {
    // no-op stub — wire real Firebase impl when project is available
  }

  @override
  Future<void> logEvent(String name, {Map<String, Object?>? params}) async {
    // no-op stub
  }
}
