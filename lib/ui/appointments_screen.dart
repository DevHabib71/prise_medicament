import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'common.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  Future<void> _edit(BuildContext context, [Appointment? a]) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => _AppointmentForm(appointment: a)),
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.appointments)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: Text(l.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
        children: [
          if (state.appointments.isEmpty) EmptyMessage(l.noAppointments),
          for (final a in state.appointments)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Icon(
                  a.dateTime.isBefore(DateTime.now())
                      ? Icons.event_available
                      : Icons.event,
                ),
                title: Text(a.doctor),
                subtitle: Text(
                  [
                    formatDayTime(a.dateTime),
                    if (a.place.isNotEmpty) a.place,
                    if (a.note.isNotEmpty) a.note,
                  ].join('\n'),
                ),
                onTap: () => _edit(context, a),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppointmentForm extends StatefulWidget {
  const _AppointmentForm({this.appointment});

  final Appointment? appointment;

  @override
  State<_AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<_AppointmentForm> {
  final _formKey = GlobalKey<FormState>();
  late final _old = widget.appointment;
  late final _doctor = TextEditingController(text: _old?.doctor);
  late final _place = TextEditingController(text: _old?.place);
  late final _note = TextEditingController(text: _old?.note);
  late DateTime _date =
      _old?.dateTime ??
      DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day + 1,
        9,
      );

  @override
  void dispose() {
    _doctor.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    await state.repo.saveAppointment(
      Appointment(
        id: _old?.id,
        profileId: _old?.profileId ?? state.profile!.id!,
        doctor: _doctor.text.trim(),
        dateTime: _date,
        place: _place.text.trim(),
        note: _note.text.trim(),
      ),
    );
    await state.refresh();
    await state.askPermissions();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final state = context.read<AppState>();
    if (!await confirm(context, '${context.l10n.delete} ?')) return;
    await state.repo.deleteAppointment(_old!.id!);
    await state.refresh();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(_old == null ? l.addAppointment : l.editAppointment),
        actions: [
          if (_old != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _doctor,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l.doctor),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l.required : null,
            ),
            gap,
            DateField(
              label: l.dateTime,
              value: _date,
              onChanged: (d) => setState(
                () => _date = DateTime(
                  d.year,
                  d.month,
                  d.day,
                  _date.hour,
                  _date.minute,
                ),
              ),
            ),
            gap,
            OutlinedButton.icon(
              onPressed: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_date),
                );
                if (t != null) {
                  setState(
                    () => _date = DateTime(
                      _date.year,
                      _date.month,
                      _date.day,
                      t.hour,
                      t.minute,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.schedule),
              label: Text(formatTime(_date)),
            ),
            gap,
            TextFormField(
              controller: _place,
              decoration: InputDecoration(labelText: l.place),
            ),
            gap,
            TextFormField(
              controller: _note,
              maxLines: 3,
              decoration: InputDecoration(labelText: l.note),
            ),
            gap,
            FilledButton(onPressed: _save, child: Text(l.save)),
          ],
        ),
      ),
    );
  }
}
