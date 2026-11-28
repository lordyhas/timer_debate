import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/speech_spec.dart';
import '../labels.dart';
import 'speech_widgets.dart';

/// The speeches of a round, current one highlighted. Tapping one selects it.
///
/// Horizontal (compact chips) on narrow screens, vertical (full rows) in the
/// side panel of wide screens.
class SpeechTimeline extends StatelessWidget {
  /// Creates the timeline.
  const SpeechTimeline({
    super.key,
    required this.speeches,
    required this.index,
    required this.done,
    required this.onSelect,
    this.axis = Axis.horizontal,
  });

  /// Speeches in order.
  final List<SpeechSpec> speeches;

  /// Index of the current speech.
  final int index;

  /// Indexes of the speeches already timed.
  final Set<int> done;

  /// Called with the index of the tapped speech.
  final ValueChanged<int> onSelect;

  /// Layout direction.
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    if (axis == Axis.vertical) {
      return ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: speeches.length,
        itemBuilder: (context, i) => SpeechTile(
          spec: speeches[i],
          selected: i == index,
          done: done.contains(i) && i != index,
          onTap: () => onSelect(i),
        ),
      );
    }
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: speeches.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => _TimelineChip(
          spec: speeches[i],
          selected: i == index,
          done: done.contains(i) && i != index,
          onTap: () => onSelect(i),
        ),
      ),
    );
  }
}

class _TimelineChip extends StatelessWidget {
  const _TimelineChip({
    required this.spec,
    required this.selected,
    required this.done,
    required this.onTap,
  });

  final SpeechSpec spec;
  final bool selected;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = teamColor(spec.team);
    return Semantics(
      selected: selected,
      button: true,
      label: '${l10n.speechTitle(spec)}, ${formatClock(spec.duration)}',
      excludeSemantics: true,
      child: Material(
        color: selected
            ? color.withValues(alpha: 0.16)
            : theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (done) ...[
                  Icon(Icons.check_circle_rounded, size: 18, color: color),
                  const SizedBox(width: 6),
                ],
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.speechBadge(spec),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatClock(spec.duration),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
