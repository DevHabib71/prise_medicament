import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'common.dart';
import 'labels.dart';
import 'medications_screen.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  Future<void> _restock(BuildContext context, Medication med) async {
    final state = context.read<AppState>();
    var text = '';
    final value = await showDialog<double>(
      context: context,
      builder: (c) {
        void submit() {
          final v = double.tryParse(text.replaceAll(',', '.'));
          Navigator.pop(c, v != null && v.isFinite && v > 0 ? v : null);
        }

        return AlertDialog(
          title: Text(c.l10n.restock),
          content: TextField(
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: c.l10n.quantityAdded),
            onChanged: (v) => text = v,
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(c.l10n.cancel),
            ),
            FilledButton(onPressed: submit, child: Text(c.l10n.add)),
          ],
        );
      },
    );
    if (value == null) return;
    await state.repo.addStock(med.id!, value);
    await state.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final meds =
        context
            .watch<AppState>()
            .medications
            .where((m) => m.stock != null)
            .toList()
          // Les médicaments à renouveler d'abord.
          ..sort((a, b) => (a.lowStock ? 0 : 1) - (b.lowStock ? 0 : 1));

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (meds.isEmpty) EmptyMessage(l.noStock),
        for (final m in meds)
          Card(
            color: m.lowStock ? scheme.errorContainer : null,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    leading: MedicationAvatar(m),
                    title: Text('${m.name} ${m.dosage}'.trim()),
                    subtitle: Text(
                      [
                        l.units(quantity(m.stock!)),
                        if (m.lowStock) l.toRenew,
                      ].join(' • '),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _restock(context, m),
                      icon: const Icon(Icons.add),
                      label: Text(l.restock),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
