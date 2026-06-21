import 'package:json_annotation/json_annotation.dart';

import '../../../../models/global_event.dart';

part 'photo_dto.g.dart';

// Picsum Photos API response shape: GET https://picsum.photos/v2/list
@JsonSerializable()
class PhotoDto {
  const PhotoDto({
    required this.id,
    required this.author,
    required this.width,
    required this.height,
    required this.url,
    required this.downloadUrl,
  });

  final String id;
  final String author;
  final int width;
  final int height;

  /// Unsplash source URL — not used as imageUrl directly.
  final String url;

  /// Direct image URL: https://picsum.photos/id/<id>/<width>/<height>
  @JsonKey(name: 'download_url')
  final String downloadUrl;

  factory PhotoDto.fromJson(Map<String, dynamic> json) =>
      _$PhotoDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PhotoDtoToJson(this);

  static const _eventTitles = [
    'Design Systems Summit',
    'Creative Workshop',
    'Visual Arts Meetup',
    'Photography Exhibition',
    'UI Craft Session',
    'Open Studio Day',
    'Portfolio Showcase',
    'Creative Sprint',
    'Visual Storytelling Talk',
    'Artistic Review',
  ];

  GlobalEvent toEvent() {
    final numId = int.tryParse(id) ?? id.hashCode.abs();
    final now = DateTime.now();
    return GlobalEvent(
      id: numId,
      title: _eventTitles[numId % _eventTitles.length],
      description:
          'Curated by $author. An immersive global event exploring creativity, '
          'design, and visual storytelling.',
      imageUrl: 'https://picsum.photos/id/$id/600/360',
      eventDate: DateTime(now.year, now.month, now.day)
          .add(Duration(days: (numId % 30) + 1)),
    );
  }
}
