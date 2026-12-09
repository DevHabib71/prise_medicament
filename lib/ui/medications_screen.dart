import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'common.dart';
import 'labels.dart';
import 'medication_form_screen.dart';

Future<void> openMedicationForm(BuildContext context, [Medication? med]) async {
  final state = context.read<AppState>();
  final schedule = med == null ? null : await state.repo.scheduleOf(med.id!);
  if (!context.mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => MedicationFormScreen(
        profileId: state.profile!.id!,
        medication: med,
        schedule: schedule,
      ),
    ),
  );
}

class MedicationAvatar extends StatelessWidget {
  const MedicationAvatar(this.med, {super.key});

  final Medication med;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 28,
    backgroundImage: med.photo == null ? null : MemoryImage(med.photo!),
    child: med.photo == null ? const Icon(Icons.medication) : null,
  );
}

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final meds = context.watch<AppState>().medications;
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      children: [
        if (meds.isEmpty) EmptyMessage(l.noMeds),
        for (final m in meds)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: MedicationAvatar(m),
              title: Text(m.name),
              subtitle: Text(
                [
                  if (m.dosage.isNotEmpty) m.dosage,
                  formLabel(l, m.form),
                ].join(' • '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openMedicationForm(context, m),
            ),
          ),
      ],
    );
  }
}
