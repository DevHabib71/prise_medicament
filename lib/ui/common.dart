import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'labels.dart';

extension ContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String formatTime(DateTime d) => DateFormat.Hm('fr').format(d);
String formatDate(DateTime d) => DateFormat('d MMM yyyy', 'fr').format(d);
String formatDayTime(DateTime d) =>
    DateFormat('EEEE d MMMM, HH:mm', 'fr').format(d);

Future<bool> confirm(
  BuildContext context,
  String message, {
  String? title,
  String? action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: title == null ? null : Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(c.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(action ?? c.l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium,
    ),
  );
}

/// Champ affichant une date, ouvrant le sélecteur au toucher.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.first,
    this.last,
    this.emptyText,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;
  final String? emptyText;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () async {
      final min = first ?? DateTime(1900);
      final max = last ?? DateTime(2100);
      var initial = value ?? DateTime.now();
      if (initial.isBefore(min)) initial = min;
      if (initial.isAfter(max)) initial = max;
      final picked = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: min,
        lastDate: max,
      );
      if (picked != null) onChanged(picked);
    },
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: value != null && onClear != null
            ? IconButton(
                tooltip: context.l10n.delete,
                icon: const Icon(Icons.clear),
                onPressed: onClear,
              )
            : const Icon(Icons.calendar_today),
      ),
      child: Text(
        value == null
            ? emptyText ?? context.l10n.chooseDate
            : formatDate(value!),
      ),
    ),
  );
}

/// Une prise avec ses trois actions.
class IntakeCard extends StatelessWidget {
  const IntakeCard(this.intake, {super.key, this.showDate = false});

  final Intake intake;
  final bool showDate;

  Future<void> _take(BuildContext context) async {
    final state = context.read<AppState>();
    final l = context.l10n;
    if (intake.dueAt.difference(DateTime.now()) > const Duration(hours: 2)) {
      final ok = await confirm(
        context,
        l.earlyText(formatDayTime(intake.dueAt)),
        title: l.earlyTitle,
        action: l.markTaken,
      );
      if (!ok) return;
    }
    await state.setStatus(intake, IntakeStatus.taken);
  }

  Future<void> _postpone(BuildContext context) async {
    final state = context.read<AppState>();
    final minutes = await showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(c.l10n.postponeBy),
        children: [
          for (final n in const [15, 30, 60])
            SimpleDialogOption(
              padding: const EdgeInsets.all(20),
              onPressed: () => Navigator.pop(c, n),
              child: Text(
                c.l10n.minutes(n),
                style: Theme.of(c).textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
    if (minutes == null) return;
    await state.setStatus(
      intake,
      IntakeStatus.postponed,
      postponedTo: DateTime.now().add(Duration(minutes: minutes)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final late = intake.isLate(now);

    final status = switch (intake.status) {
      IntakeStatus.taken => l.takenAt(
        formatTime(intake.actualAt ?? intake.scheduledAt),
      ),
      IntakeStatus.postponed => l.postponedUntil(
        formatTime(intake.postponedTo!),
      ),
      _ => statusLabel(l, intake, now),
    };
    final (icon, color) = switch (intake.status) {
      IntakeStatus.taken => (Icons.check_circle, Colors.green.shade800),
      IntakeStatus.skipped => (Icons.remove_circle, Colors.grey.shade700),
      _ when late => (Icons.warning, theme.colorScheme.error),
      _ => (Icons.schedule, theme.colorScheme.primary),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              showDate
                  ? formatDayTime(intake.scheduledAt)
                  : formatTime(intake.scheduledAt),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${intake.medicationName} ${intake.dosage}'.trim(),
              style: theme.textTheme.titleMedium,
            ),
            if (intake.mealRule != MealRule.none)
              Text(mealLabel(l, intake.mealRule)),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: intake.isOpen
                  ? [
                      FilledButton.icon(
                        onPressed: () => _take(context),
                        icon: const Icon(Icons.check),
                        label: Text(l.markTaken),
                      ),
                      OutlinedButton(
                        onPressed: () => _postpone(context),
                        child: Text(l.postpone),
                      ),
                      OutlinedButton(
                        onPressed: () => context.read<AppState>().setStatus(
                          intake,
                          IntakeStatus.skipped,
                        ),
                        child: Text(l.skip),
                      ),
                    ]
                  : [
                      TextButton.icon(
                        onPressed: () => context.read<AppState>().setStatus(
                          intake,
                          IntakeStatus.pending,
                        ),
                        icon: const Icon(Icons.undo),
                        label: Text(l.undo),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}
