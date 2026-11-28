import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/presets.dart';
import '../../models/speech_spec.dart';
import '../widgets/speech_widgets.dart';
import 'timer_page.dart';

/// Single-speech mode: a LiDUC preset, or a speech with custom times.
class FreeSpeechPage extends StatelessWidget {
  /// Creates the page.
  const FreeSpeechPage({super.key});

  void _start(BuildContext context, SpeechSpec spec) {
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimerPage(speeches: [spec], title: l10n.freeModeTitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sectionStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.freeModeTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Text(l10n.presets, style: sectionStyle),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      for (final spec in SpeechPresets.all)
                        SpeechTile(
                          spec: spec,
                          subtitle: spec == SpeechPresets.sevenMinutes
                              ? '${l10n.presetSevenMinutes} · '
                                    '${_protected(l10n, spec)}'
                              : null,
                          onTap: () => _start(context, spec),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Text(l10n.customSpeech, style: sectionStyle),
              ),
              _CustomSpeechCard(onStart: (spec) => _start(context, spec)),
            ],
          ),
        ),
      ),
    );
  }

  static String _protected(AppLocalizations l10n, SpeechSpec spec) =>
      l10n.protectedSummary(
        formatClock(spec.protectedStart),
        formatClock(spec.protectedEnd),
      );
}

/// Sliders for a custom speech. The protected times can never add up to more
/// than the duration, so there is no invalid state to report.
class _CustomSpeechCard extends StatefulWidget {
  const _CustomSpeechCard({required this.onStart});

  final ValueChanged<SpeechSpec> onStart;

  @override
  State<_CustomSpeechCard> createState() => _CustomSpeechCardState();
}

class _CustomSpeechCardState extends State<_CustomSpeechCard> {
  static const _minDuration = 60;
  static const _maxDuration = 900;
  static const _durationStep = 30;
  static const _protectedStep = 15;

  int _duration = 300;
  int _start = 30;
  int _end = 30;

  SpeechSpec get _spec => SpeechSpec(
    id: 'custom',
    kind: SpeechKind.custom,
    duration: Duration(seconds: _duration),
    protectedStart: Duration(seconds: _start),
    protectedEnd: Duration(seconds: _end),
  );

  void _setDuration(int value) => setState(() {
    _duration = value;
    _start = _start.clamp(0, _duration);
    _end = _end.clamp(0, _duration - _start);
  });

  void _setStart(int value) => setState(() {
    _start = value;
    _end = _end.clamp(0, _duration - _start);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final maxEnd = _duration - _start;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.customSpeechHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            _SliderRow(
              label: l10n.duration,
              seconds: _duration,
              min: _minDuration,
              max: _maxDuration,
              step: _durationStep,
              onChanged: _setDuration,
            ),
            _SliderRow(
              label: l10n.protectedStart,
              seconds: _start,
              min: 0,
              max: _duration,
              step: _protectedStep,
              onChanged: _setStart,
            ),
            _SliderRow(
              label: l10n.protectedEnd,
              seconds: _end,
              min: 0,
              max: maxEnd,
              step: _protectedStep,
              onChanged: (v) => setState(() => _end = v),
            ),
            const SizedBox(height: 8),
            PhaseBar(spec: _spec),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => widget.onStart(_spec),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.startSpeech),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.seconds,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  final String label;
  final int seconds;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = max > min;
    final value = formatClock(Duration(seconds: seconds));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Slider(
          value: seconds.toDouble(),
          min: min.toDouble(),
          max: enabled ? max.toDouble() : min + 1.0,
          divisions: enabled ? ((max - min) / step).ceil() : null,
          label: value,
          semanticFormatterCallback: (_) => '$label $value',
          onChanged: enabled
              ? (v) => onChanged(
                  // Snap to the step, but allow the exact maximum.
                  ((v / step).round() * step).clamp(min, max),
                )
              : null,
        ),
      ],
    );
  }
}
