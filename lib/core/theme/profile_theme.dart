import 'package:flutter/material.dart';

import '../../models/workspace_profile.dart';

/// Branding tokens exposed through the theme so any widget can adapt at runtime
/// via Theme.of(context).extension<ProfileTheme>().
@immutable
class ProfileTheme extends ThemeExtension<ProfileTheme> {
  const ProfileTheme({
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.cornerRadius,
    required this.isMonochrome,
    required this.isVibrant,
  });

  final Color accent;
  final Color accentDark;
  final Color accentSoft;
  final double cornerRadius;
  final bool isMonochrome;
  final bool isVibrant;

  factory ProfileTheme.fromProfile(WorkspaceProfile p) => ProfileTheme(
        accent: p.accent,
        accentDark: p.accentDark,
        accentSoft: p.accentSoft,
        cornerRadius: p.cornerRadius,
        isMonochrome: p.isMonochrome,
        isVibrant: p.isVibrant,
      );

  /// Radius for "pill"-like elements. Corporate stays square; Creative rounds.
  double get pillRadius => isMonochrome ? 2 : cornerRadius + 8;

  /// Marker shape used on calendar cells and list dots.
  BoxShape get markerShape => isMonochrome ? BoxShape.rectangle : BoxShape.circle;

  BorderRadius get cardRadius => BorderRadius.circular(cornerRadius);

  @override
  ProfileTheme copyWith({
    Color? accent,
    Color? accentDark,
    Color? accentSoft,
    double? cornerRadius,
    bool? isMonochrome,
    bool? isVibrant,
  }) {
    return ProfileTheme(
      accent: accent ?? this.accent,
      accentDark: accentDark ?? this.accentDark,
      accentSoft: accentSoft ?? this.accentSoft,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      isMonochrome: isMonochrome ?? this.isMonochrome,
      isVibrant: isVibrant ?? this.isVibrant,
    );
  }

  @override
  ProfileTheme lerp(covariant ProfileTheme? other, double t) {
    if (other == null) return this;
    return ProfileTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      accentDark: Color.lerp(accentDark, other.accentDark, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      cornerRadius: lerpDouble(cornerRadius, other.cornerRadius, t),
      isMonochrome: t < 0.5 ? isMonochrome : other.isMonochrome,
      isVibrant: t < 0.5 ? isVibrant : other.isVibrant,
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
