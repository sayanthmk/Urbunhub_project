import '../../../models/global_event.dart';

abstract class EventsRepository {
  Future<List<GlobalEvent>> getEvents();
}
