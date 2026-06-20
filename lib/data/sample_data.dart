import 'package:flutter/material.dart';

import '../models/global_event.dart';
import '../models/todo.dart';
import '../models/workspace_profile.dart';

/// Static seed data. In the production app this would come from Hive (profiles,
/// todos) and a Retrofit service (events). Here it stands in for the demo.
class SampleData {
  const SampleData._();

  static const List<WorkspaceProfile> profiles = [
    WorkspaceProfile(
      id: 'personal',
      name: 'Personal',
      icon: Icons.person_outline,
      accent: Color(0xFF378ADD),
      accentDark: Color(0xFF0C447C),
      accentSoft: Color(0xFFE6F1FB),
      cornerRadius: 14,
      brandStyle: BrandStyle.neutral,
    ),
    WorkspaceProfile(
      id: 'work',
      name: 'Work',
      icon: Icons.work_outline,
      accent: Color(0xFF1D9E75),
      accentDark: Color(0xFF085041),
      accentSoft: Color(0xFFE1F5EE),
      cornerRadius: 10,
      brandStyle: BrandStyle.neutral,
    ),
    WorkspaceProfile(
      id: 'corporate',
      name: 'Corporate',
      icon: Icons.account_balance_outlined,
      accent: Color(0xFF444441),
      accentDark: Color(0xFF2C2C2A),
      accentSoft: Color(0xFFF1EFE8),
      cornerRadius: 2,
      brandStyle: BrandStyle.structured,
    ),
    WorkspaceProfile(
      id: 'creative',
      name: 'Creative',
      icon: Icons.palette_outlined,
      accent: Color(0xFFD4537E),
      accentDark: Color(0xFF72243E),
      accentSoft: Color(0xFFFBEAF0),
      cornerRadius: 22,
      brandStyle: BrandStyle.vibrant,
    ),
  ];

  static Map<String, List<Todo>> seedTodos() => {
        'personal': const [
          Todo(id: 'p1', text: 'Book dentist appointment'),
          Todo(id: 'p2', text: 'Pay electricity bill', done: true),
          Todo(id: 'p3', text: 'Call mom this weekend'),
        ],
        'work': const [
          Todo(id: 'w1', text: 'Review PR #482 - auth bug fix'),
          Todo(id: 'w2', text: 'Sprint planning notes', done: true),
          Todo(id: 'w3', text: 'Update migration doc'),
          Todo(id: 'w4', text: 'Reply to recruiter email'),
        ],
        'corporate': const [
          Todo(id: 'c1', text: 'Q3 board deck - final review'),
          Todo(id: 'c2', text: 'Sign vendor compliance form'),
          Todo(id: 'c3', text: 'Schedule stakeholder sync', done: true),
        ],
        'creative': const [
          Todo(id: 'cr1', text: 'Sketch new app icon concepts'),
          Todo(id: 'cr2', text: 'Color palette exploration', done: true),
          Todo(id: 'cr3', text: 'Record demo reel voiceover'),
        ],
      };

  /// Events with programmatically generated dates, relative to "now".
  static List<GlobalEvent> events() {
    final now = DateTime.now();
    final raw = [
      (
        1,
        'Design Systems Meetup',
        'A community gathering for product designers and engineers to share patterns, tooling, and lessons from building scalable design systems.',
        2,
      ),
      (
        2,
        'Open Source Hack Day',
        'A full-day collaborative session where contributors tackle open issues across community-maintained Flutter packages.',
        5,
      ),
      (
        3,
        'Mobile Dev Summit',
        'Talks and workshops covering the latest in cross-platform mobile development, state management, and performance tuning.',
        9,
      ),
      (
        4,
        'UI Craft Workshop',
        'Hands-on workshop focused on motion design, micro-interactions, and building distinctive interface identities.',
        14,
      ),
      (
        5,
        'API Architecture Talk',
        'A deep dive into designing resilient, versioned REST and GraphQL APIs for multi-tenant systems.',
        18,
      ),
      (
        6,
        'Founders Coffee Hour',
        'An informal monthly meetup for early-stage builders to trade notes on shipping and growth.',
        23,
      ),
    ];

    return raw
        .map(
          (e) => GlobalEvent(
            id: e.$1,
            title: e.$2,
            description: e.$3,
            imageUrl: 'https://picsum.photos/seed/event${e.$1}/600/360',
            eventDate: DateTime(now.year, now.month, now.day).add(Duration(days: e.$4)),
          ),
        )
        .toList();
  }
}
