abstract class AnalyticsService {
  Future<void> logProfileSwapped(String profileId);
  Future<void> logEvent(String name, {Map<String, Object?>? params});
}
