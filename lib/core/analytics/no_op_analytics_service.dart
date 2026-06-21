import 'analytics_service.dart';

class NoOpAnalyticsService implements AnalyticsService {
  @override
  Future<void> logProfileSwapped(String profileId) async {}

  @override
  Future<void> logEvent(String name, {Map<String, Object?>? params}) async {}
}
