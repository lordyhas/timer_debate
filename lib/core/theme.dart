import 'package:flutter/material.dart';

import '../models/speech_spec.dart';
import '../timer/speech_phase.dart';

/// Fixed colors of the app. Phase colors are the same in both themes so that
/// a phase is always recognised at a glance.
abstract final class AppColors {
  /// Brand color, from the teal of the original web timer.
  static const brand = Color(0xFF0097A7);

  /// Government team.
  static const government = Color(0xFF2F6FDE);

  /// Opposition team.
  static const opposition = Color(0xFFE0603F);

  /// Protected time (no questions).
  static const protectedTime = Color(0xFFE09A00);

  /// Questions allowed.
  static const openTime = Color(0xFF0E9F6E);

  /// Grace period.
  static const grace = Color(0xFF5B5BD6);

  /// Overtime.
  static const overtime = Color(0xFFDC2626);

  /// Preparation.
  static const preparation = Color(0xFF64748B);
}

/// Color that stands for [phase].
Color phaseColor(SpeechPhase phase) => switch (phase) {
  SpeechPhase.preparation => AppColors.preparation,
  SpeechPhase.protectedStart ||
  SpeechPhase.protectedEnd => AppColors.protectedTime,
  SpeechPhase.open => AppColors.openTime,
  SpeechPhase.grace => AppColors.grace,
  SpeechPhase.overtime => AppColors.overtime,
};

/// Color of [team], or the brand color for speeches without a team.
Color teamColor(Team? team) => switch (team) {
  Team.government => AppColors.government,
  Team.opposition => AppColors.opposition,
  null => AppColors.brand,
};

/// Builds the Material 3 theme for [brightness].
ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );
}
