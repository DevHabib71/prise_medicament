import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l = context.l10n;
    final now = DateTime.now();
    final today = dayOf(now);

    final late = state.intakes.where((i) => i.isLate(now)).toList();
    final next = state.intakes
        .where((i) => i.isOpen && !i.dueAt.isBefore(now))
        .firstOrNull;
    final todays = state.intakes
        .where(
          (i) => dayOf(i.scheduledAt) == today && !i.isLate(now) && i != next,
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      children: [
        if (kIsWeb)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.info),
              title: Text(l.webDemo),
            ),
          ),
        if (!state.permissionsOk)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.notifications_off),
              title: Text(l.notifDisabled),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: state.askPermissions,
                  child: Text(l.allow),
                ),
              ),
            ),
          ),
        if (late.isNotEmpty) ...[
          SectionTitle(l.late, color: Theme.of(context).colorScheme.error),
          for (final i in late)
            IntakeCard(
              i,
              key: ValueKey(i.id),
              showDate: dayOf(i.scheduledAt) != today,
            ),
        ],
        if (next != null) ...[
          SectionTitle(l.next),
          IntakeCard(
            next,
            key: ValueKey(next.id),
            showDate: dayOf(next.scheduledAt) != today,
          ),
        ],
        if (todays.isNotEmpty) ...[
          SectionTitle(l.todayIntakes),
          for (final i in todays) IntakeCard(i, key: ValueKey(i.id)),
        ],
        if (!state.intakes.any((i) => dayOf(i.scheduledAt) == today))
          EmptyMessage(l.noIntakes),
      ],
    );
  }
}
