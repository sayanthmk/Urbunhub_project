import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme/profile_theme.dart';
import '../../models/global_event.dart';
import '../../state/workspace_controller.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<GlobalEvent> _eventsForDay(List<GlobalEvent> all, DateTime day) {
    return all.where((e) => isSameDay(e.eventDate, day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final events = controller.events;
    final profile = controller.activeProfile;

    // Calendar cells and markers adapt at runtime from the active profile.
    final cellRadius = t.isMonochrome ? BorderRadius.circular(2) : BorderRadius.circular(t.cornerRadius);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMMM yyyy').format(_focusedDay),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.accentSoft,
                borderRadius: BorderRadius.circular(t.isMonochrome ? 2 : 12),
              ),
              child: Text(
                t.isMonochrome ? '${profile.name.toUpperCase()} THEME' : '${profile.name} theme',
                style: TextStyle(
                  fontSize: 11,
                  color: t.accentDark,
                  letterSpacing: t.isMonochrome ? 0.5 : 0,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(t.cornerRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          ),
          child: TableCalendar<GlobalEvent>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            headerVisible: false,
            selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
            eventLoader: (d) => _eventsForDay(events, d),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onPageChanged: (focused) => _focusedDay = focused,
            calendarStyle: CalendarStyle(
              isTodayHighlighted: true,
              todayDecoration: BoxDecoration(
                color: t.accent,
                borderRadius: cellRadius,
                shape: BoxShape.rectangle,
              ),
              selectedDecoration: BoxDecoration(
                color: t.accentDark,
                borderRadius: cellRadius,
                shape: BoxShape.rectangle,
              ),
              defaultDecoration: BoxDecoration(borderRadius: cellRadius, shape: BoxShape.rectangle),
              weekendDecoration: BoxDecoration(borderRadius: cellRadius, shape: BoxShape.rectangle),
              outsideDaysVisible: false,
              markersMaxCount: 1,
            ),
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(fontSize: 11, color: Colors.black45),
              weekendStyle: TextStyle(fontSize: 11, color: Colors.black45),
            ),
            calendarBuilders: CalendarBuilders<GlobalEvent>(
              markerBuilder: (context, day, dayEvents) {
                if (dayEvents.isEmpty) return const SizedBox.shrink();
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 5),
                    width: t.isMonochrome ? 5 : 6,
                    height: t.isMonochrome ? 5 : 6,
                    decoration: BoxDecoration(
                      color: t.accent,
                      shape: t.markerShape,
                      borderRadius: t.isMonochrome ? BorderRadius.zero : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text('Upcoming markers',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54)),
        const SizedBox(height: 4),
        for (final e in events.take(4))
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x14000000))),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: t.accent, shape: t.markerShape),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(e.title, style: const TextStyle(fontSize: 13))),
                Text(
                  DateFormat('MMM d').format(e.eventDate),
                  style: const TextStyle(fontSize: 11, color: Colors.black38),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
