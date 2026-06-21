import 'package:flutter_test/flutter_test.dart';
import 'package:workspace_engine/features/events/data/dto/photo_dto.dart';

void main() {
  group('PhotoDto.toEvent() — Picsum Photos API', () {
    PhotoDto makePhoto({String id = '1'}) => PhotoDto(
          id: id,
          author: 'Test Author',
          width: 5616,
          height: 3744,
          url: 'https://unsplash.com/photos/example',
          downloadUrl: 'https://picsum.photos/id/$id/5616/3744',
        );

    test('maps numeric id from string', () {
      final event = makePhoto(id: '5').toEvent();
      expect(event.id, 5);
    });

    test('uses picsum CDN url as imageUrl at 600x360', () {
      final event = makePhoto(id: '3').toEvent();
      expect(event.imageUrl, 'https://picsum.photos/id/3/600/360');
    });

    test('description mentions the author', () {
      final event = makePhoto(id: '1').toEvent();
      expect(event.description, contains('Test Author'));
    });

    test('generates a future eventDate', () {
      final event = makePhoto(id: '1').toEvent();
      final todayFloor = DateTime.now();
      final floor = DateTime(todayFloor.year, todayFloor.month, todayFloor.day);
      expect(event.eventDate.isAfter(floor), isTrue,
          reason: 'eventDate must be at least 1 day ahead');
    });

    test('eventDate is deterministic for same id', () {
      final e1 = makePhoto(id: '7').toEvent();
      final e2 = makePhoto(id: '7').toEvent();
      expect(e1.eventDate, e2.eventDate);
    });

    test('different ids produce different eventDates', () {
      final e1 = makePhoto(id: '1').toEvent();
      final e2 = makePhoto(id: '2').toEvent();
      expect(e1.eventDate, isNot(e2.eventDate));
    });

    test('fromJson round-trips Picsum response shape', () {
      final json = {
        'id': '42',
        'author': 'Anita Austvika',
        'width': 5000,
        'height': 3333,
        'url': 'https://unsplash.com/photos/xyz',
        'download_url': 'https://picsum.photos/id/42/5000/3333',
      };
      final dto = PhotoDto.fromJson(json);
      expect(dto.id, '42');
      expect(dto.author, 'Anita Austvika');
      expect(dto.downloadUrl, 'https://picsum.photos/id/42/5000/3333');
    });
  });
}
