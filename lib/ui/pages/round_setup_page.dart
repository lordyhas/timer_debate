import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/round_format.dart';
import '../../models/speech_spec.dart';
import '../../settings/settings_cubit.dart';
import '../widgets/speech_widgets.dart';
import 'timer_page.dart';

/// Sets up a full round: format of each team, optional preparation, and a
/// live preview of the speech order.
class RoundSetupPage extends StatefulWidget {
  /// Creates the setup page, starting from the last format used.
  const RoundSetupPage({super.key});

  @override
  State<RoundSetupPage> createState() => _RoundSetupPageState();
}

class _RoundSetupPageState extends State<RoundSetupPage> {
  late RoundFormat _format = context.read<SettingsCubit>().state.lastFormat;

  void _start() {
    final l10n = AppLocalizations.of(context);
    context.read<SettingsCubit>().update(
      (s) => s.copyWith(lastFormat: _format),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            TimerPage(speeches: _format.speeches(), title: l10n.roundModeTitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final speeches = _format.speeches();

    final government = _TeamFormatCard(
      team: Team.government,
      extended: _format.governmentExtended,
      hint: l10n.governmentFormatHint(
        _format.governmentExtended ? 'extended' : 'standard',
      ),
      onChanged: (v) =>
          setState(() => _format = _format.copyWith(governmentExtended: v)),
    );
    final opposition = _TeamFormatCard(
      team: Team.opposition,
      extended: _format.oppositionExtended,
      hint: l10n.oppositionFormatHint(
        _format.oppositionExtended ? 'extended' : 'standard',
      ),
      onChanged: (v) =>
          setState(() => _format = _format.copyWith(oppositionExtended: v)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.roundModeTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              LayoutBuilder(
                builder: (context, constraints) => constraints.maxWidth >= 600
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: government),
                            const SizedBox(width: 12),
                            Expanded(child: opposition),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          government,
                          const SizedBox(height: 12),
                          opposition,
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  value: _format.includePreparation,
                  onChanged: (v) => setState(
                    () => _format = _format.copyWith(includePreparation: v),
                  ),
                  secondary: const Icon(Icons.edit_note_rounded),
                  title: Text(l10n.includePreparation),
                  subtitle: Text(l10n.includePreparationHint),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                // Wraps under the title on narrow screens.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    Text(
                      l10n.speechOrder,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n.teamTotals,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      for (final spec in speeches) SpeechTile(spec: spec),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: FilledButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.startRound),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TeamFormatCard extends StatelessWidget {
  const _TeamFormatCard({
    required this.team,
    required this.extended,
    required this.hint,
    required this.onChanged,
  });

  final Team team;
  final bool extended;
  final String hint;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = teamColor(team);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  team == Team.government ? l10n.government : l10n.opposition,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.formatStandard)),
                  ButtonSegment(value: true, label: Text(l10n.formatExtended)),
                ],
                selected: {extended},
                showSelectedIcon: false,
                onSelectionChanged: (s) => onChanged(s.single),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
