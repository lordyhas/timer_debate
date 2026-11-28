import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// Small stopwatch for a point of information (POI).
///
/// The LiDUC guide gives at most 10 s to ask the question and 10 to 20 s to
/// answer it. The bar fills over 20 s with a mark at 10 s, and its label
/// switches from "Question" to "Answer", then "Done".
class PoiTimer extends StatefulWidget {
  /// Creates the POI timer. The button is enabled only when [enabled]
  /// (questions allowed and the speech running).
  const PoiTimer({super.key, required this.enabled});

  /// Whether a POI can be started now.
  final bool enabled;

  /// Longest time for the question.
  static const questionTime = Duration(seconds: 10);

  /// Longest time for the question and the answer together.
  static const totalTime = Duration(seconds: 20);

  /// Fixed height, so the layout does not move when a POI starts.
  static const double height = 76;

  @override
  State<PoiTimer> createState() => _PoiTimerState();
}

class _PoiTimerState extends State<PoiTimer> {
  final _stopwatch = Stopwatch();
  Timer? _ticker;

  bool get _active => _ticker != null;

  void _start() {
    _stopwatch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      // Keep showing "Done" for a few seconds, then hide.
      if (_stopwatch.elapsed >
          PoiTimer.totalTime + const Duration(seconds: 3)) {
        _stop();
      } else {
        setState(() {});
      }
    });
    setState(() {});
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch.stop();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SizedBox(
      height: PoiTimer.height,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: !_active
            ? Center(
                key: const ValueKey('idle'),
                child: Tooltip(
                  message: l10n.poiTooltip,
                  child: OutlinedButton.icon(
                    onPressed: widget.enabled ? _start : null,
                    icon: const Icon(Icons.front_hand_outlined),
                    label: Text(l10n.poi),
                  ),
                ),
              )
            : _ActivePoi(
                key: const ValueKey('active'),
                elapsed: _stopwatch.elapsed,
                onClose: _stop,
                l10n: l10n,
                theme: theme,
              ),
      ),
    );
  }
}

class _ActivePoi extends StatelessWidget {
  const _ActivePoi({
    super.key,
    required this.elapsed,
    required this.onClose,
    required this.l10n,
    required this.theme,
  });

  final Duration elapsed;
  final VoidCallback onClose;
  final AppLocalizations l10n;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final (label, color) = elapsed < PoiTimer.questionTime
        ? (l10n.poiQuestion, AppColors.brand)
        : elapsed < PoiTimer.totalTime
        ? (l10n.poiAnswer, AppColors.grace)
        : (l10n.poiDone, AppColors.overtime);
    final shown = elapsed > PoiTimer.totalTime ? PoiTimer.totalTime : elapsed;
    final progress = shown.inMilliseconds / PoiTimer.totalTime.inMilliseconds;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Material(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 4, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      '${l10n.poi} · $label',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatClock(shown),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    IconButton(
                      onPressed: onClose,
                      tooltip: l10n.close,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      LinearProgressIndicator(
                        value: progress,
                        color: color,
                        backgroundColor: color.withValues(alpha: 0.2),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      // Mark at 10 s: end of the question.
                      Container(
                        width: 2,
                        height: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
