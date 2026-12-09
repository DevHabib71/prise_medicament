import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/pdf_service.dart';
import '../services/schedule_engine.dart';
import '../state/app_state.dart';
import 'common.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _days = 30;
  int? _medicationId;
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = dayOf(DateTime.now());

  List<Intake> _period = [];
  List<Intake> _monthIntakes = [];
  Object? _loaded;

  Future<void> _load(AppState state) async {
    final profileId = state.profile?.id;
    final key = (state.revision, profileId, _days, _month);
    if (key == _loaded || profileId == null) return;
    _loaded = key;
    final now = DateTime.now();
    final period = await state.repo.intakes(
      DateTime(now.year, now.month, now.day - _days + 1),
      DateTime(now.year, now.month, now.day + 1),
      profileId: profileId,
    );
    final month = await state.repo.intakes(
      _month,
      DateTime(_month.year, _month.month + 1),
      profileId: profileId,
    );
    if (mounted && key == _loaded) {
      setState(() {
        _period = period;
        _monthIntakes = month;
      });
    }
  }

  Future<void> _export(AppState state) async {
    final l = context.l10n;
    final now = DateTime.now();
    final bytes = await buildHistoryPdf(
      l10n: l,
      profile: state.profile!,
      intakes: _period.where(_matches).toList(),
      from: DateTime(now.year, now.month, now.day - _days + 1),
      now: now,
    );
    await Printing.sharePdf(bytes: bytes, filename: 'historique.pdf');
  }

  bool _matches(Intake i) =>
      _medicationId == null || i.medicationId == _medicationId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _load(state);
    final l = context.l10n;
    final theme = Theme.of(context);
    final now = DateTime.now();

    // Le médicament filtré peut avoir été supprimé ou le profil changé.
    if (!state.medications.any((m) => m.id == _medicationId)) {
      _medicationId = null;
    }
    final filtered = _period.where(_matches).toList();
    final total = adherenceOf(filtered, now);
    final dayList = _monthIntakes
        .where((i) => _matches(i) && dayOf(i.scheduledAt) == _selected)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        DropdownButtonFormField<int?>(
          key: ValueKey((state.profile?.id, _medicationId)),
          initialValue: _medicationId,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: null, child: Text(l.allMeds)),
            for (final m in state.medications)
              DropdownMenuItem(value: m.id, child: Text(m.name)),
          ],
          onChanged: (v) => setState(() => _medicationId = v),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final n in const [7, 30, 90])
              ChoiceChip(
                label: Text(l.lastDays(n)),
                selected: _days == n,
                onSelected: (_) => setState(() => _days = n),
              ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(l.adherence, style: theme.textTheme.titleMedium),
                Text(
                  total.percent == null ? '–' : '${total.percent} %',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  total.due == 0
                      ? l.noData
                      : l.takenOutOf(total.taken, total.due),
                ),
                if (_medicationId == null)
                  for (final m in state.medications)
                    _medRow(
                      m,
                      adherenceOf(
                        filtered.where((i) => i.medicationId == m.id),
                        now,
                      ),
                    ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: total.due == 0 ? null : () => _export(state),
          icon: const Icon(Icons.picture_as_pdf),
          label: Text(l.exportPdf),
        ),
        const SizedBox(height: 12),
        _calendar(context, now),
        SectionTitle(DateFormat('EEEE d MMMM', 'fr').format(_selected)),
        if (dayList.isEmpty) EmptyMessage(l.noIntakeThatDay),
        for (final i in dayList) IntakeCard(i, key: ValueKey(i.id)),
      ],
    );
  }

  Widget _medRow(Medication m, Adherence a) => a.percent == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${m.name} : ${a.percent} %'),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: a.percent! / 100, minHeight: 10),
            ],
          ),
        );

  /// Couleur et pictogramme d'un jour : le pictogramme permet de lire le
  /// calendrier sans distinguer les couleurs.
  (Color, IconData)? _dayMark(DateTime day, DateTime now) {
    final list = _monthIntakes.where(
      (i) => _matches(i) && dayOf(i.scheduledAt) == day,
    );
    final a = adherenceOf(list, now);
    if (a.due == 0) return null;
    if (a.taken == a.due) return (Colors.green.shade800, Icons.check);
    if (a.taken == 0) return (Colors.red.shade800, Icons.close);
    return (Colors.orange.shade900, Icons.remove);
  }

  Widget _calendar(BuildContext context, DateTime now) {
    final l = context.l10n;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = _month.weekday - 1;

    Widget cell(int index) {
      final n = index - offset + 1;
      if (n < 1 || n > days) return const SizedBox.shrink();
      final day = DateTime(_month.year, _month.month, n);
      final mark = _dayMark(day, now);
      return Semantics(
        button: true,
        selected: day == _selected,
        label: formatDate(day),
        child: InkWell(
          onTap: () => setState(() => _selected = day),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(
                width: 2,
                color: day == _selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text('$n'),
                  Icon(
                    mark?.$2 ?? Icons.circle,
                    size: 18,
                    color: mark?.$1 ?? Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget legend(IconData icon, Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 4),
        Text(text),
      ],
    );

    void move(int delta) => setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _selected = _month;
      _monthIntakes = [];
    });

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l.previousMonth,
              onPressed: () => move(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM('fr').format(_month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l.nextMonth,
              onPressed: () => move(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 0.85,
          children: [
            for (var i = 0; i < 7; i++)
              Center(
                child: FittedBox(
                  child: Text(
                    DateFormat.E('fr').format(DateTime(2024, 1, i + 1)),
                  ),
                ),
              ),
            for (var i = 0; i < offset + days; i++) cell(i),
          ],
        ),
        Wrap(
          spacing: 16,
          children: [
            legend(Icons.check, Colors.green.shade800, l.legendAll),
            legend(Icons.remove, Colors.orange.shade900, l.legendPartial),
            legend(Icons.close, Colors.red.shade800, l.legendNone),
          ],
        ),
      ],
    );
  }
}
