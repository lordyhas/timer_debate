import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timer_debate/models/round_format.dart';
import 'package:timer_debate/services/platform_services.dart';
import 'package:timer_debate/settings/settings_cubit.dart';
import 'package:timer_debate/timer/speech_timer_cubit.dart';
import 'package:timer_debate/ui/pages/timer_page.dart';
import 'package:timer_debate/ui/widgets/poi_timer.dart';
import 'package:timer_debate/ui/widgets/speech_timeline.dart';
import 'package:timer_debate/ui/widgets/timer_dial.dart';

import 'helpers.dart';

void main() {
  testWidgets('home offers both modes', (tester) async {
    await pumpApp(tester);
    expect(find.text('Timer LiDUC'), findsOneWidget);
    expect(find.text('Ronde complète'), findsOneWidget);
    expect(find.text('Discours libre'), findsOneWidget);
  });

  testWidgets('English is used when chosen', (tester) async {
    await pumpApp(tester, prefs: {'localeCode': 'en'});
    expect(find.text('Full round'), findsOneWidget);
  });

  testWidgets('round setup previews the speech order live', (tester) async {
    setScreenSize(tester, const Size(500, 1400));
    await pumpApp(tester);
    await tester.tap(find.text('Ronde complète'));
    await tester.pumpAndSettle();

    expect(find.text('Chef de l\'opposition'), findsNWidgets(2));
    expect(find.text('10:00'), findsNothing);

    await tester.tap(find.text('Allongé').last); // opposition
    await tester.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('Chef de l\'opposition'), findsOneWidget);
  });

  testWidgets('starting a round opens the timer, ready', (tester) async {
    setScreenSize(tester, const Size(500, 1000));
    await pumpApp(tester);
    await tester.tap(find.text('Ronde complète'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Commencer la ronde'));
    await tester.pumpAndSettle();

    expect(find.byType(TimerDial), findsOneWidget);
    expect(find.text('Prêt'), findsOneWidget);
    expect(find.text('6:00'), findsWidgets);
  });

  group('timer page', () {
    late FakeTimeSource clock;

    Future<PlatformServices> pumpTimer(WidgetTester tester, Size size) async {
      setScreenSize(tester, size);
      clock = FakeTimeSource();
      final services = await pumpApp(tester);
      final context = tester.element(find.text('Ronde complète'));
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TimerPage(
            speeches: const RoundFormat().speeches(),
            title: 'Ronde',
            timeSource: clock,
            tickInterval: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return services;
    }

    SpeechTimerCubit timerOf(WidgetTester tester) =>
        tester.element(find.byType(TimerDial)).read<SpeechTimerCubit>();

    Future<void> runFor(WidgetTester tester, Duration d) async {
      clock.advance(d);
      timerOf(tester).tick();
      await tester.pumpAndSettle();
    }

    testWidgets('runs through the phases of the PM opening', (tester) async {
      final services = await pumpTimer(tester, const Size(500, 1000));

      await tester.tap(find.byTooltip('Démarrer'));
      await tester.pumpAndSettle();
      expect(find.text('Temps protégé'), findsOneWidget);
      expect(
        (services.screenAwake as FakeScreenAwake).calls.last,
        isTrue,
        reason: 'screen kept on while running',
      );
      final poi = find.widgetWithText(OutlinedButton, 'POI');
      expect(tester.widget<OutlinedButton>(poi).onPressed, isNull);

      await runFor(tester, const Duration(seconds: 31));
      expect(find.text('Questions permises'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(poi).onPressed, isNotNull);
      expect(find.text('5:29'), findsOneWidget);

      await runFor(tester, const Duration(seconds: 334));
      expect(find.text('Temps de grâce'), findsOneWidget);
      expect(find.text('+0:05'), findsOneWidget);

      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(find.textContaining('En pause'), findsOneWidget);
      expect((services.screenAwake as FakeScreenAwake).calls.last, isFalse);
    });

    testWidgets('POI stopwatch opens and closes', (tester) async {
      await pumpTimer(tester, const Size(500, 1000));
      timerOf(tester).start();
      await runFor(tester, const Duration(seconds: 40));

      await tester.tap(find.widgetWithText(OutlinedButton, 'POI'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('POI · Question'), findsOneWidget);

      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();
      expect(find.byType(PoiTimer), findsOneWidget);
      expect(find.text('POI · Question'), findsNothing);
    });

    testWidgets('next speech loads the CO opening', (tester) async {
      await pumpTimer(tester, const Size(500, 1000));
      await tester.tap(find.byTooltip('Discours suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Chef de l\'opposition'), findsOneWidget);
      expect(find.text('2 / 6'), findsOneWidget);
      expect(find.text('7:00'), findsWidgets);
    });

    testWidgets('switching while running asks first', (tester) async {
      await pumpTimer(tester, const Size(500, 1000));
      timerOf(tester).start();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Discours suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Changer de discours ?'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 6'), findsOneWidget);
      expect(timerOf(tester).state.isRunning, isTrue);
    });

    testWidgets('keyboard: space toggles, arrows switch speech', (
      tester,
    ) async {
      await pumpTimer(tester, const Size(500, 1000));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(timerOf(tester).state.isRunning, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(timerOf(tester).state.status, TimerStatus.paused);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('2 / 6'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('1 / 6'), findsOneWidget);
    });

    testWidgets('wide screens show the speech list on the side', (
      tester,
    ) async {
      await pumpTimer(tester, const Size(1400, 900));
      final timeline = tester.widget<SpeechTimeline>(
        find.byType(SpeechTimeline),
      );
      expect(timeline.axis, Axis.vertical);
    });

    for (final size in const [
      Size(360, 640), // small phone, portrait
      Size(740, 360), // phone, landscape
      Size(1024, 600), // small tablet, landscape
      Size(1920, 1080), // desktop
    ]) {
      testWidgets('lays out without overflow at $size', (tester) async {
        await pumpTimer(tester, size);
        timerOf(tester).start();
        await runFor(tester, const Duration(seconds: 40));
        await tester.tap(find.widgetWithText(OutlinedButton, 'POI'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Fermer'));
        await tester.pumpAndSettle();
      });
    }

    testWidgets('grace setting reaches the running timer', (tester) async {
      await pumpTimer(tester, const Size(500, 1000));
      final settings = tester
          .element(find.byType(TimerDial))
          .read<SettingsCubit>();
      await settings.update((s) => s.copyWith(graceSeconds: 30));
      await tester.pumpAndSettle();
      expect(timerOf(tester).state.grace, const Duration(seconds: 30));
    });
  });

  testWidgets('free mode: custom speech never exceeds its duration', (
    tester,
  ) async {
    setScreenSize(tester, const Size(500, 1600));
    await pumpApp(tester);
    await tester.tap(find.text('Discours libre'));
    await tester.pumpAndSettle();

    expect(find.text('Personnalisé'), findsOneWidget);
    final sliders = find.byType(Slider);
    // Drag the duration to the minimum: protected times are clamped.
    await tester.drag(sliders.at(0), const Offset(-1000, 0));
    await tester.pumpAndSettle();
    expect(find.text('1:00'), findsOneWidget);

    await tester.tap(find.text('Démarrer ce discours'));
    await tester.pumpAndSettle();
    expect(find.byType(TimerDial), findsOneWidget);
    expect(find.byType(SpeechTimeline), findsNothing);
  });

  testWidgets('settings page changes the theme', (tester) async {
    setScreenSize(tester, const Size(600, 1400));
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
