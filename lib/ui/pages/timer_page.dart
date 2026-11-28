import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/speech_spec.dart';
import '../../round/round_cubit.dart';
import '../../services/alert_service.dart';
import '../../services/platform_services.dart';
import '../../settings/app_settings.dart';
import '../../settings/settings_cubit.dart';
import '../../timer/speech_timer_cubit.dart';
import '../../timer/time_source.dart';
import '../widgets/poi_timer.dart';
import '../widgets/speech_timeline.dart';
import '../widgets/speech_widgets.dart';
import '../widgets/timer_controls.dart';
import '../widgets/timer_dial.dart';
import 'settings_page.dart';

/// Times a sequence of speeches: a full round, or a single speech.
class TimerPage extends StatelessWidget {
  /// Creates the page for [speeches] (at least one), titled [title].
  const TimerPage({
    super.key,
    required this.speeches,
    required this.title,
    this.timeSource,
    this.tickInterval = const Duration(milliseconds: 100),
  });

  /// Speeches in order.
  final List<SpeechSpec> speeches;

  /// App bar title.
  final String title;

  /// Clock for the timer; tests pass a fake one.
  final TimeSource? timeSource;

  /// Display refresh rate while running; tests pass null.
  final Duration? tickInterval;

  @override
  Widget build(BuildContext context) {
    final grace = context.read<SettingsCubit>().state.grace;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RoundCubit(speeches)),
        BlocProvider(
          create: (_) => SpeechTimerCubit(
            spec: speeches.first,
            grace: grace,
            timeSource: timeSource,
            tickInterval: tickInterval,
          ),
        ),
      ],
      child: _TimerView(title: title),
    );
  }
}

class _TimerView extends StatefulWidget {
  const _TimerView({required this.title});

  final String title;

  @override
  State<_TimerView> createState() => _TimerViewState();
}

class _TimerViewState extends State<_TimerView> {
  late final StreamSubscription<Object?> _alerts;
  late final PlatformServices _services;

  @override
  void initState() {
    super.initState();
    _services = context.read<PlatformServices>();
    final settings = context.read<SettingsCubit>();
    _alerts = AlertService(
      vibrator: _services.vibrator,
      settings: () => settings.state,
    ).listen(context.read<SpeechTimerCubit>().events);
  }

  @override
  void dispose() {
    _alerts.cancel();
    unawaited(_services.screenAwake.keepOn(false));
    super.dispose();
  }

  SpeechTimerCubit get _timer => context.read<SpeechTimerCubit>();
  RoundCubit get _round => context.read<RoundCubit>();

  /// Moves to the speech at [index], asking first if a speech is running.
  Future<void> _goTo(int index) async {
    final round = _round.state;
    if (index < 0 || index >= round.speeches.length || index == round.index) {
      return;
    }
    final timer = _timer.state;
    if (timer.isRunning && !await _confirmSwitch()) return;
    if (!mounted) return;
    _round.goTo(index, markCurrentDone: timer.elapsed > Duration.zero);
  }

  Future<bool> _confirmSwitch() => _confirm(
    title: AppLocalizations.of(context).switchSpeechTitle,
    body: AppLocalizations.of(context).switchSpeechBody,
    confirm: AppLocalizations.of(context).switchSpeechConfirm,
  );

  Future<bool> _confirm({
    required String title,
    required String body,
    required String confirm,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _onPopBlocked() async {
    final l10n = AppLocalizations.of(context);
    final leave = await _confirm(
      title: l10n.leaveTitle,
      body: l10n.leaveBody,
      confirm: l10n.leaveConfirm,
    );
    if (leave && mounted) {
      _timer.pause();
      Navigator.of(context).pop();
    }
  }

  static bool get _hasKeyboard =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<RoundCubit, RoundState>(
          listenWhen: (a, b) => a.index != b.index,
          listener: (context, round) => _timer.load(
            round.current,
            grace: context.read<SettingsCubit>().state.grace,
          ),
        ),
        BlocListener<SpeechTimerCubit, SpeechTimerState>(
          listenWhen: (a, b) => a.status != b.status,
          listener: (context, timer) => _services.screenAwake.keepOn(
            timer.isRunning && context.read<SettingsCubit>().state.keepScreenOn,
          ),
        ),
        BlocListener<SettingsCubit, AppSettings>(
          listenWhen: (a, b) => a.grace != b.grace,
          listener: (context, settings) => _timer.setGrace(settings.grace),
        ),
      ],
      child: BlocBuilder<SpeechTimerCubit, SpeechTimerState>(
        buildWhen: (a, b) =>
            a.status != b.status || a.phase != b.phase || a.spec != b.spec,
        builder: (context, timer) {
          final tint = timer.status == TimerStatus.idle
              ? Colors.transparent
              : phaseColor(timer.phase).withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.16 : 0.10,
                );
          return PopScope(
            canPop: !timer.isRunning,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _onPopBlocked();
            },
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.space): _timer.toggle,
                const SingleActivator(LogicalKeyboardKey.keyR): _timer.reset,
                const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                    _goTo(_round.state.index + 1),
                const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                    _goTo(_round.state.index - 1),
              },
              child: Focus(
                autofocus: true,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(
                    end: Color.alphaBlend(tint, theme.colorScheme.surface),
                  ),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, background, child) => Scaffold(
                    backgroundColor: background,
                    appBar: AppBar(
                      title: Text(widget.title),
                      actions: [
                        IconButton(
                          tooltip: l10n.settings,
                          icon: const Icon(Icons.tune_rounded),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SettingsPage(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    body: child,
                  ),
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final landscape =
                            constraints.maxWidth > constraints.maxHeight;
                        // Phones in landscape: too short for a column.
                        if (landscape && constraints.maxHeight < 560) {
                          return _compactLandscapeLayout(constraints.maxWidth);
                        }
                        if (landscape && constraints.maxWidth >= 840) {
                          return _wideLayout();
                        }
                        return _narrowLayout();
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _narrowLayout() {
    return BlocBuilder<RoundCubit, RoundState>(
      builder: (context, round) => Column(
        children: [
          if (!round.isSingle) ...[
            const SizedBox(height: 4),
            SpeechTimeline(
              speeches: round.speeches,
              index: round.index,
              done: round.done,
              onSelect: _goTo,
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: SpeechHeader(
              spec: round.current,
              position: round.isSingle
                  ? null
                  : '${round.index + 1} / ${round.speeches.length}',
            ),
          ),
          Expanded(child: _dialArea()),
          _bottomArea(round),
        ],
      ),
    );
  }

  Widget _wideLayout() {
    return BlocBuilder<RoundCubit, RoundState>(
      builder: (context, round) => Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                  child: SpeechHeader(
                    spec: round.current,
                    position: round.isSingle
                        ? null
                        : '${round.index + 1} / ${round.speeches.length}',
                  ),
                ),
                Expanded(child: _dialArea()),
                _bottomArea(round),
              ],
            ),
          ),
          if (!round.isSingle)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 16, 16),
              child: SizedBox(
                width: 340,
                child: Card(
                  child: SpeechTimeline(
                    axis: Axis.vertical,
                    speeches: round.speeches,
                    index: round.index,
                    done: round.done,
                    onSelect: _goTo,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Dial on the left, everything else in a scrollable column on the right.
  Widget _compactLandscapeLayout(double width) {
    return BlocBuilder<RoundCubit, RoundState>(
      builder: (context, round) => Row(
        children: [
          Expanded(child: _dialArea()),
          SizedBox(
            width: (width * 0.5).clamp(300.0, 420.0),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  if (!round.isSingle)
                    SpeechTimeline(
                      speeches: round.speeches,
                      index: round.index,
                      done: round.done,
                      onSelect: _goTo,
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: SpeechHeader(
                      spec: round.current,
                      position: round.isSingle
                          ? null
                          : '${round.index + 1} / ${round.speeches.length}',
                    ),
                  ),
                  _bottomArea(round),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialArea() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 460),
          child: BlocBuilder<SpeechTimerCubit, SpeechTimerState>(
            builder: (context, timer) =>
                TimerDial(state: timer, onTap: _timer.toggle),
          ),
        ),
      ),
    );
  }

  Widget _bottomArea(RoundState round) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return BlocBuilder<SpeechTimerCubit, SpeechTimerState>(
      buildWhen: (a, b) =>
          a.status != b.status || a.phase != b.phase || a.spec != b.spec,
      builder: (context, timer) {
        final over = timer.phase.isOver;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (timer.spec.hasOpenTime)
                PoiTimer(
                  key: ValueKey(timer.spec.id),
                  enabled: timer.isRunning && timer.questionsAllowed,
                )
              else if (over && !round.hasNext && !round.isSingle)
                SizedBox(
                  height: PoiTimer.height,
                  child: Center(
                    child: Chip(
                      avatar: const Icon(Icons.flag_rounded),
                      label: Text(l10n.roundFinished),
                    ),
                  ),
                )
              else
                const SizedBox(height: PoiTimer.height),
              const SizedBox(height: 8),
              TimerControls(
                status: timer.status,
                onToggle: _timer.toggle,
                onReset: _timer.reset,
                showNext: !round.isSingle,
                onNext: round.hasNext ? () => _goTo(round.index + 1) : null,
                highlightNext: over && round.hasNext,
              ),
              if (_hasKeyboard) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.keyboardHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
