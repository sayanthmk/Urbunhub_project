import 'package:json_annotation/json_annotation.dart';

import '../../../../models/global_event.dart';

part 'photo_dto.g.dart';

@JsonSerializable()
class PhotoDto {
  const PhotoDto({
    required this.id,
    required this.title,
    required this.url,
    required this.thumbnailUrl,
  });

  final int id;
  final String title;
  final String url;
  final String thumbnailUrl;

  factory PhotoDto.fromJson(Map<String, dynamic> json) =>
      _$PhotoDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PhotoDtoToJson(this);

  GlobalEvent toEvent() {
    final now = DateTime.now();
    final offsetDays = (id % 30) + 1;
    return GlobalEvent(
      id: id,
      title: title,
      description:
          'Global event sourced from the events feed. ID: $id. '
          'Tap to view full details and related information.',
      imageUrl: url,
      eventDate: DateTime(now.year, now.month, now.day)
          .add(Duration(days: offsetDays)),
    );
  }
}
