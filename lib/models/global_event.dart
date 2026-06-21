import 'package:flutter/foundation.dart';

@immutable
class GlobalEvent {
  const GlobalEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.eventDate,
  });

  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime eventDate;
}
