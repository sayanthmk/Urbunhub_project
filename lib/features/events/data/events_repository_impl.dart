import 'package:injectable/injectable.dart';

import '../../../models/global_event.dart';
import '../domain/events_repository.dart';
import 'events_api_service.dart';

@LazySingleton(as: EventsRepository)
class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl(this._api);

  final EventsApiService _api;

  @override
  Future<List<GlobalEvent>> getEvents() async {
    final photos = await _api.getPhotos();
    return photos.take(6).map((p) => p.toEvent()).toList();
  }
}
