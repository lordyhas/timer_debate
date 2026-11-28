import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../timer/speech_timer_cubit.dart';

/// Reset, start / pause and next-speech buttons.
///
/// The main button is large and centered: it is the one used all the time.
class TimerControls extends StatelessWidget {
  /// Creates the controls.
  const TimerControls({
    super.key,
    required this.status,
    required this.onToggle,
    required this.onReset,
    this.onNext,
    this.highlightNext = false,
    this.showNext = true,
  });

  /// Current timer status, which picks the main button icon.
  final TimerStatus status;

  /// Start or pause.
  final VoidCallback onToggle;

  /// Back to the start of the speech.
  final VoidCallback onReset;

  /// Go to the next speech; null disables the button.
  final VoidCallback? onNext;

  /// Emphasises the next button, once the current speech is over.
  final bool highlightNext;

  /// Whether the next button has a place (false in single-speech mode).
  final bool showNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final running = status == TimerStatus.running;
    final mainLabel = switch (status) {
      TimerStatus.idle => l10n.start,
      TimerStatus.running => l10n.pause,
      TimerStatus.paused => l10n.resume,
    };

    const sideSize = Size.square(56);
    final reset = IconButton.filledTonal(
      onPressed: status == TimerStatus.idle ? null : onReset,
      tooltip: l10n.reset,
      icon: const Icon(Icons.replay_rounded),
      style: IconButton.styleFrom(fixedSize: sideSize),
    );
    final next = !showNext
        ? SizedBox.fromSize(size: sideSize)
        : highlightNext
        ? IconButton.filled(
            onPressed: onNext,
            tooltip: l10n.nextSpeech,
            icon: const Icon(Icons.skip_next_rounded),
            style: IconButton.styleFrom(fixedSize: sideSize),
          )
        : IconButton.filledTonal(
            onPressed: onNext,
            tooltip: l10n.nextSpeech,
            icon: const Icon(Icons.skip_next_rounded),
            style: IconButton.styleFrom(fixedSize: sideSize),
          );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        reset,
        const SizedBox(width: 28),
        Tooltip(
          message: mainLabel,
          child: FilledButton(
            onPressed: onToggle,
            style: FilledButton.styleFrom(
              fixedSize: const Size.square(84),
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              backgroundColor: theme.colorScheme.primary,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(running),
                size: 44,
                semanticLabel: mainLabel,
              ),
            ),
          ),
        ),
        const SizedBox(width: 28),
        next,
      ],
    );
  }
}
