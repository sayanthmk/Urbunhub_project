import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/profile_theme.dart';
import '../../models/global_event.dart';
import '../../models/todo.dart';
import '../../state/workspace_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final profile = controller.activeProfile;
    final todos = controller.todos;
    final events = controller.events;
    final progress = controller.todos.isEmpty
        ? 0.0
        : controller.progressPercent / 100.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // ── greeting ─────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [t.accent, t.accentDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(t.cornerRadius + 2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.80),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('EEEE, MMM d').format(DateTime.now()),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.70),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: t.isMonochrome ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius:
                      t.isMonochrome ? BorderRadius.circular(6) : null,
                ),
                child: Icon(profile.icon, color: Colors.white, size: 24),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ── progress row ─────────────────────────────────────────────
        Row(
          children: [
            // circular progress
            Container(
              width: 100,
              height: 100,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(t.cornerRadius),
                border:
                    Border.all(color: Colors.black.withValues(alpha: 0.07)),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    backgroundColor: const Color(0xFFE8E8E4),
                    valueColor: AlwaysStoppedAnimation<Color>(t.accent),
                    strokeCap: StrokeCap.round,
                  ),
                  Text(
                    '${controller.progressPercent}%',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: t.accentDark,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // stats column
            Expanded(
              child: Column(
                children: [
                  _StatRow(
                    icon: Icons.checklist_rounded,
                    label: 'Completed',
                    value: '${controller.doneCount} / ${todos.length}',
                    accent: t.accentDark,
                    bg: t.accentSoft,
                    radius: t.cornerRadius,
                  ),
                  const SizedBox(height: 8),
                  _StatRow(
                    icon: Icons.public_outlined,
                    label: 'Events',
                    value: '${events.length} upcoming',
                    accent: Colors.black87,
                    bg: const Color(0xFFEFEFEC),
                    radius: t.cornerRadius,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── tasks section ─────────────────────────────────────────────
        _SectionHeader(
          title: 'Tasks',
          actionLabel: 'See all',
          onAction: () => context.go('/todos'),
        ),
        const SizedBox(height: 8),

        if (todos.isEmpty)
          _EmptyCard(
            icon: Icons.checklist_rounded,
            message: 'No tasks yet — tap to add one',
            onTap: () => context.go('/todos'),
            accent: t.accent,
            accentSoft: t.accentSoft,
            radius: t.cornerRadius,
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(t.cornerRadius),
              border: Border.all(color: Colors.black.withValues(alpha: 0.07)),
            ),
            child: Column(
              children: [
                for (int i = 0; i < todos.take(4).length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 52, color: Color(0x0F000000)),
                  _TodoRow(todo: todos[i]),
                ],
                if (todos.length > 4) ...[
                  const Divider(height: 1, color: Color(0x0F000000)),
                  InkWell(
                    onTap: () => context.go('/todos'),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(t.cornerRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Center(
                        child: Text(
                          '+${todos.length - 4} more tasks',
                          style: TextStyle(
                            fontSize: 12,
                            color: t.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

        const SizedBox(height: 20),

        // ── events section ────────────────────────────────────────────
        _SectionHeader(
          title: 'Upcoming Events',
          actionLabel: 'See all',
          onAction: () => context.go('/events'),
        ),
        const SizedBox(height: 8),

        if (events.isEmpty)
          _EmptyCard(
            icon: Icons.public_outlined,
            message: 'No events loaded yet',
            onTap: () => context.go('/events'),
            accent: t.accent,
            accentSoft: t.accentSoft,
            radius: t.cornerRadius,
          )
        else
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: events.take(5).length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _EventChip(
                event: events[i],
                radius: t.cornerRadius,
                onTap: () => context.push('/events/${events[i].id}'),
              ),
            ),
          ),
      ],
    );
  }
}

// ── sub-widgets ──────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<ProfileTheme>()!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.black38,
            letterSpacing: 0.9,
          ),
        ),
        GestureDetector(
          onTap: onAction,
          child: Text(
            actionLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: t.accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.bg,
    required this.radius,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color bg;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: accent.withValues(alpha: 0.70)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: accent,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: accent.withValues(alpha: 0.65),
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

class _TodoRow extends StatelessWidget {
  const _TodoRow({required this.todo});
  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final checkRadius =
        t.isMonochrome ? BorderRadius.circular(3) : BorderRadius.circular(40);

    return InkWell(
      onTap: () => controller.toggleTodo(todo.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: todo.done ? t.accent : Colors.transparent,
                borderRadius: checkRadius,
                border: Border.all(
                  color: todo.done ? t.accent : Colors.black26,
                  width: 1.5,
                ),
              ),
              child: todo.done
                  ? const Icon(Icons.check_rounded,
                      size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                todo.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: todo.done ? Colors.black38 : Colors.black87,
                  decoration: todo.done ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.black38,
                ),
              ),
            ),
            if (todo.done)
              const Icon(Icons.check_circle_rounded,
                  size: 14, color: Color(0xFF34C759)),
          ],
        ),
      ),
    );
  }
}

class _EventChip extends StatelessWidget {
  const _EventChip({
    required this.event,
    required this.radius,
    required this.onTap,
  });
  final GlobalEvent event;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 140,
        child: ClipRRect(
          borderRadius: br,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: event.imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    const ColoredBox(color: Color(0xFFE0E0DC)),
                errorWidget: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFE0E0DC),
                  child: Icon(Icons.broken_image_outlined,
                      color: Colors.black26),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xDD000000)],
                    stops: [0.35, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('MMM d').format(event.eventDate),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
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

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.message,
    required this.onTap,
    required this.accent,
    required this.accentSoft,
    required this.radius,
  });
  final IconData icon;
  final String message;
  final VoidCallback onTap;
  final Color accent;
  final Color accentSoft;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: accentSoft,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: accent.withValues(alpha: 0.15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: accent.withValues(alpha: 0.60)),
            const SizedBox(width: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: accent.withValues(alpha: 0.70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
