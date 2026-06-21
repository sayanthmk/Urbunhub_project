import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'dto/photo_dto.dart';

@lazySingleton
class EventsApiService {
  EventsApiService(this._dio);

  final Dio _dio;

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
