import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'dto/photo_dto.dart';

// TODO: retrofit_generator 8.x has a compile-time bug against Dart 3.11+.
// Implemented as a concrete Dio class; switch to @RestApi abstract class once
// retrofit_generator is updated (tracked: pub.dev/packages/retrofit_generator).
@lazySingleton
class EventsApiService {
  EventsApiService(this._dio);

  final Dio _dio;

  // GET https://picsum.photos/v2/list?limit=6&page=1
  Future<List<PhotoDto>> getPhotos() async {
    final response = await _dio.get<List<dynamic>>(
      '/v2/list',
      queryParameters: {'limit': 6, 'page': 1},
    );
    return (response.data as List<dynamic>)
        .map((e) => PhotoDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
