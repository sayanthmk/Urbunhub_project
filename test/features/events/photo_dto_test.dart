import 'package:flutter_test/flutter_test.dart';
import 'package:workspace_engine/features/events/data/dto/photo_dto.dart';

void main() {
  group('PhotoDto.toEvent()', () {
    PhotoDto makePhoto({int id = 1}) => PhotoDto(
          id: id,
          title: 'Test photo $id',
          url: 'https://via.placeholder.com/600/$id',
          thumbnailUrl: 'https://via.placeholder.com/150/$id',
        );

    test('maps id and title', () {
      final event = makePhoto(id: 5).toEvent();
      expect(event.id, 5);
      expect(event.title, 'Test photo 5');
    });

    test('uses url as imageUrl', () {
      final event = makePhoto(id: 3).toEvent();
      expect(event.imageUrl, contains('600'));
    });

    test('generates a future eventDate', () {
      final event = makePhoto(id: 1).toEvent();
      final today = DateTime.now();
      final todayFloor = DateTime(today.year, today.month, today.day);
      expect(event.eventDate.isAfter(todayFloor),
          isTrue,
          reason: 'eventDate must be at least 1 day ahead');
    });

    test('eventDate is deterministic for same id', () {
      final e1 = makePhoto(id: 7).toEvent();
      final e2 = makePhoto(id: 7).toEvent();
      expect(e1.eventDate, e2.eventDate);
    });

    test('different ids produce different eventDates', () {
      final e1 = makePhoto(id: 1).toEvent();
      final e2 = makePhoto(id: 2).toEvent();
      expect(e1.eventDate, isNot(e2.eventDate));
    });

    test('fromJson round-trips correctly', () {
      final json = {
        'id': 42,
        'title': 'Some title',
        'url': 'https://example.com/image.jpg',
        'thumbnailUrl': 'https://example.com/thumb.jpg',
      };
      final dto = PhotoDto.fromJson(json);
      expect(dto.id, 42);
      expect(dto.title, 'Some title');
      expect(dto.url, 'https://example.com/image.jpg');
    });
  });
}
