import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/profile_theme.dart';
import '../../models/global_event.dart';
import '../../state/workspace_controller.dart';
import 'event_details_screen.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final events = controller.events;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _EventCard(event: events[i], radius: t.cornerRadius),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.radius});
  final GlobalEvent event;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    return Material(
      color: Colors.white,
      borderRadius: br,
      child: InkWell(
        borderRadius: br,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => EventDetailsScreen(eventId: event.id)),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: br,
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CachedNetworkImage(
                imageUrl: event.imageUrl,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 120,
                  color: const Color(0xFFEDEDEA),
                  child: const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 120,
                  color: const Color(0xFFEDEDEA),
                  child: const Icon(Icons.broken_image_outlined, color: Colors.black26),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 12, color: Colors.black45),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM d, yyyy').format(event.eventDate),
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
