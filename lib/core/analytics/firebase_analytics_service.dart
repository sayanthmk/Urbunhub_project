import 'package:firebase_analytics/firebase_analytics.dart';

import 'analytics_service.dart';

class FirebaseAnalyticsService implements AnalyticsService {
  final _analytics = FirebaseAnalytics.instance;

  @override
  Future<void> logProfileSwapped(String profileId) => _analytics.logEvent(
        name: 'profile_swapped',
        parameters: {'profile': profileId},
      );

  @override
  Future<void> logEvent(String name, {Map<String, Object?>? params}) =>
      _analytics.logEvent(
        name: name,
        parameters: params == null
            ? null
            : {
                for (final e in params.entries)
                  if (e.value != null) e.key: e.value!,
              },
      );
}
