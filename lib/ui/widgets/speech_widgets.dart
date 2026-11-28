import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/speech_spec.dart';
import '../labels.dart';

/// Round badge with the role abbreviation, in the team color.
class SpeechBadge extends StatelessWidget {
  /// Creates the badge for [spec]. When [done], it shows a check mark.
  const SpeechBadge({
    super.key,
    required this.spec,
    this.done = false,
    this.radius = 20,
  });

  /// Speech the badge stands for.
  final SpeechSpec spec;

  /// Whether the speech was already timed.
  final bool done;

  /// Badge radius.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = teamColor(spec.team);
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: done ? 0.9 : 0.15),
      child: done
          ? Icon(Icons.check_rounded, color: Colors.white, size: radius)
          : Text(
              l10n.speechBadge(spec),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.7,
              ),
            ),
    );
  }
}

/// List row describing a speech: who, what, protected times and duration.
class SpeechTile extends StatelessWidget {
  /// Creates a row for [spec].
  const SpeechTile({
    super.key,
    required this.spec,
    this.subtitle,
    this.onTap,
    this.done = false,
    this.selected = false,
  });

  /// Speech to describe.
  final SpeechSpec spec;

  /// Replaces the default subtitle (kind and protected times).
  final String? subtitle;

  /// Called when the row is tapped.
  final VoidCallback? onTap;

  /// Whether the speech was already timed.
  final bool done;

  /// Whether this is the current speech.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      selected: selected,
      selectedTileColor: teamColor(spec.team).withValues(alpha: 0.12),
      leading: SpeechBadge(spec: spec, done: done),
      title: Text(l10n.speechTitle(spec)),
      subtitle: Text(
        subtitle ??
            '${l10n.kindName(spec.kind)} · ${l10n.protectedLabel(spec)}',
      ),
      trailing: Text(
        formatClock(spec.duration),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Horizontal bar showing how a speech splits into protected and open time.
class PhaseBar extends StatelessWidget {
  /// Creates the bar for [spec].
  const PhaseBar({super.key, required this.spec, this.height = 10});

  /// Speech to draw.
  final SpeechSpec spec;

  /// Bar thickness.
  final double height;

  @override
  Widget build(BuildContext context) {
    final total = spec.duration.inSeconds;
    final parts = <(int, Color)>[
      if (spec.kind == SpeechKind.preparation)
        (total, AppColors.preparation)
      else if (spec.isFullyProtected)
        (total, AppColors.protectedTime)
      else ...[
        (spec.protectedStart.inSeconds, AppColors.protectedTime),
        (
          total - spec.protectedStart.inSeconds - spec.protectedEnd.inSeconds,
          AppColors.openTime,
        ),
        (spec.protectedEnd.inSeconds, AppColors.protectedTime),
      ],
    ].where((p) => p.$1 > 0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (final (flex, color) in parts)
              Expanded(
                flex: flex,
                child: ColoredBox(color: color),
              ),
          ],
        ),
      ),
    );
  }
}

/// Who is speaking: badge, role and details of the current speech.
class SpeechHeader extends StatelessWidget {
  /// Creates the header for [spec]. [position] reads like "2 / 6".
  const SpeechHeader({super.key, required this.spec, this.position});

  /// Current speech.
  final SpeechSpec spec;

  /// Position of the speech in the round, if any.
  final String? position;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final team = spec.team;
    final details = [
      if (team != null) l10n.teamName(team),
      if (spec.roles.length == 1 || spec.roles.isEmpty)
        l10n.kindName(spec.kind),
      l10n.protectedLabel(spec),
    ].join(' · ');

    return Row(
      children: [
        SpeechBadge(spec: spec, radius: 26),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.speechTitle(spec),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                details,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (position != null)
          Text(
            position!,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
