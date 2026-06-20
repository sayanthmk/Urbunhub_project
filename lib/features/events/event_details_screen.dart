import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/profile_theme.dart';
import '../../state/workspace_controller.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});
  final int eventId;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final event = controller.eventById(eventId);
    final br = BorderRadius.circular(t.cornerRadius);

    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ClipRRect(
            borderRadius: br,
            child: CachedNetworkImage(
              imageUrl: event.imageUrl,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(height: 180, color: const Color(0xFFEDEDEA)),
              errorWidget: (_, __, ___) => Container(
                height: 180,
                color: const Color(0xFFEDEDEA),
                child: const Icon(Icons.broken_image_outlined, color: Colors.black26),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(event.title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 13, color: Colors.black45),
              const SizedBox(width: 5),
              Text(
                '${DateFormat('MMM d, yyyy').format(event.eventDate)}  ·  Global event',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(event.description,
              style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.black54)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: t.accentSoft, borderRadius: br),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: t.accentDark),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Read-only feed · synced from the global events service',
                    style: TextStyle(fontSize: 12, color: t.accentDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
