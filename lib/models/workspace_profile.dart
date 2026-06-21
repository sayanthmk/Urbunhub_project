import 'package:flutter/material.dart';

enum BrandStyle { neutral, structured, vibrant }

@immutable
class WorkspaceProfile {
  const WorkspaceProfile({
    required this.id,
    required this.name,
    required this.icon,
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.cornerRadius,
    required this.brandStyle,
  });

  final String id;
  final String name;
  final IconData icon;

  /// Primary accent used for highlights, today-cell, active states.
  final Color accent;

  /// Darker accent shade for text on soft backgrounds.
  final Color accentDark;

  /// Soft tinted background derived from the accent.
  final Color accentSoft;

  /// Base corner radius. Corporate uses sharp corners, Creative uses round.
  final double cornerRadius;

  final BrandStyle brandStyle;

  bool get isMonochrome => brandStyle == BrandStyle.structured;
  bool get isVibrant => brandStyle == BrandStyle.vibrant;
}
