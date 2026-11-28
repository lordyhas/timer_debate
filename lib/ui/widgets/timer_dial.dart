import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/speech_spec.dart';
import '../../timer/speech_phase.dart';
import '../../timer/speech_timer_cubit.dart';
import '../labels.dart';

/// The big round timer: a ring split into the phases of the speech, with the
/// time left (or the time over) in the middle.
///
/// The ring shows the whole speech: protected parts in amber, the question
/// period in green. The part already spoken is drawn in full color. Past the
/// end, a thin outer ring fills up during the grace period, then turns red.
class TimerDial extends StatelessWidget {
  /// Creates the dial for [state]. Tapping it calls [onTap].
  const TimerDial({super.key, required this.state, this.onTap});

  /// Timer snapshot to display.
  final SpeechTimerState state;

  /// Called when the dial is tapped (start / pause).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final phase = state.phase;
    final color = phaseColor(phase);
    final isOver = phase.isOver;

    final time = isOver
        ? '+${formatClock(state.overtime)}'
        : formatClock(ceilToSecond(state.remaining));
    final status = switch (state.status) {
      TimerStatus.idle => l10n.phaseReady,
      TimerStatus.paused => '${l10n.phasePaused} · ${l10n.phaseName(phase)}',
      TimerStatus.running => l10n.phaseName(phase),
    };
    final semantics = isOver
        ? l10n.overtimeSemantics(formatClock(state.overtime))
        : l10n.remainingSemantics(time);

    return Semantics(
      button: onTap != null,
      label: '$semantics. $status',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: CustomPaint(
              painter: _DialPainter(
                spec: state.spec,
                grace: state.grace,
                elapsed: state.elapsed,
                trackColor: theme.colorScheme.surfaceContainerHighest,
                knobBorder: theme.colorScheme.surface,
              ),
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: 0.62,
                  child: FittedBox(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time,
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 96,
                            fontWeight: FontWeight.w600,
                            height: 1.05,
                            letterSpacing: -2,
                            color: isOver ? color : theme.colorScheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: theme.textTheme.titleMedium!.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: state.status == TimerStatus.idle
                                ? theme.colorScheme.onSurfaceVariant
                                : color,
                          ),
                          child: Text(status),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.ofDuration(formatClock(state.spec.duration)),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.spec,
    required this.grace,
    required this.elapsed,
    required this.trackColor,
    required this.knobBorder,
  });

  final SpeechSpec spec;
  final Duration grace;
  final Duration elapsed;
  final Color trackColor;
  final Color knobBorder;

  static const _top = -math.pi / 2;
  static const _full = 2 * math.pi;

  double _fraction(Duration t) =>
      (t.inMicroseconds / spec.duration.inMicroseconds).clamp(0.0, 1.0);

  /// Phase segments of the ring, as (from, to, color) fractions of the speech.
  List<(double, double, Color)> _segments() {
    if (spec.kind == SpeechKind.preparation) {
      return [(0, 1, AppColors.preparation)];
    }
    if (spec.isFullyProtected) return [(0, 1, AppColors.protectedTime)];
    final openFrom = _fraction(spec.protectedStart);
    final openTo = 1 - _fraction(spec.protectedEnd);
    return [
      if (openFrom > 0) (0, openFrom, AppColors.protectedTime),
      (openFrom, openTo, AppColors.openTime),
      if (openTo < 1) (openTo, 1, AppColors.protectedTime),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.05;
    final outerWidth = stroke * 0.35;
    final radius = size.shortestSide / 2 - stroke / 2 - outerWidth * 2.5;
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final progress = _fraction(elapsed);

    Paint arcPaint(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;

    canvas.drawCircle(center, radius, arcPaint(trackColor, stroke));

    for (final (from, to, color) in _segments()) {
      canvas.drawArc(
        rect,
        _top + _full * from,
        _full * (to - from),
        false,
        arcPaint(color.withValues(alpha: 0.25), stroke),
      );
      final spokenTo = math.min(to, progress);
      if (spokenTo > from) {
        canvas.drawArc(
          rect,
          _top + _full * from,
          _full * (spokenTo - from),
          false,
          arcPaint(color, stroke),
        );
      }
    }

    // Grace and overtime: a thin ring around the dial.
    final over = elapsed - spec.duration;
    if (over > Duration.zero) {
      final outerRect = Rect.fromCircle(
        center: center,
        radius: radius + stroke / 2 + outerWidth * 1.5,
      );
      final inGrace = over < grace;
      final sweep = inGrace
          ? _full * (over.inMicroseconds / grace.inMicroseconds)
          : _full;
      canvas.drawArc(
        outerRect,
        _top,
        sweep,
        false,
        arcPaint(inGrace ? AppColors.grace : AppColors.overtime, outerWidth)
          ..strokeCap = StrokeCap.round,
      );
    }

    // Knob at the current position while the speech is under way.
    if (progress > 0 && progress < 1) {
      final angle = _top + _full * progress;
      final knob = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final color = phaseColor(phaseAt(spec, grace, elapsed));
      canvas
        ..drawCircle(knob, stroke * 0.85, Paint()..color = knobBorder)
        ..drawCircle(knob, stroke * 0.6, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.elapsed != elapsed ||
      old.spec != spec ||
      old.grace != grace ||
      old.trackColor != trackColor ||
      old.knobBorder != knobBorder;
}
