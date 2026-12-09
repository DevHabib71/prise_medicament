import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'common.dart';
import 'labels.dart';

class MedicationFormScreen extends StatefulWidget {
  const MedicationFormScreen({
    super.key,
    required this.profileId,
    this.medication,
    this.schedule,
  });

  final int profileId;
  final Medication? medication;
  final Schedule? schedule;

  @override
  State<MedicationFormScreen> createState() => _MedicationFormScreenState();
}

class _MedicationFormScreenState extends State<MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Medication? _med = widget.medication;
  late final Schedule? _old = widget.schedule;
  late final bool _hadTimes = _old?.times.isNotEmpty ?? false;

  late final _name = TextEditingController(text: _med?.name);
  late final _dosage = TextEditingController(text: _med?.dosage);
  late final _perDose = TextEditingController(
    text: quantity(_med?.unitsPerDose ?? 1),
  );
  late final _stock = TextEditingController(
    text: _med?.stock == null ? '' : quantity(_med!.stock!),
  );
  late final _threshold = TextEditingController(
    text: _med?.alertThreshold == null ? '' : quantity(_med!.alertThreshold!),
  );
  late final _interval = TextEditingController(
    text: '${_old?.intervalHours ?? 8}',
  );

  late MedForm _form = _med?.form ?? MedForm.tablet;
  late Uint8List? _photo = _med?.photo;
  late bool _trackStock = _med?.stock != null;
  late bool _scheduled = _med == null || _hadTimes;
  late Frequency _frequency = _old?.frequency ?? Frequency.daily;
  late final List<int> _times = _hadTimes ? [..._old!.times] : [8 * 60];
  late final Set<int> _weekdays = {...?_old?.weekdays};
  late DateTime _start = _old?.startDate ?? dayOf(DateTime.now());
  late DateTime? _end = _old?.endDate;
  late MealRule _meal = _old?.mealRule ?? MealRule.none;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _dosage, _perDose, _stock, _threshold, _interval]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _number(String text) {
    final v = double.tryParse(text.trim().replaceAll(',', '.'));
    return v == null || !v.isFinite || v < 0 ? null : v;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 75,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _photo = bytes);
  }

  Future<void> _pickTime([int? index]) async {
    final current = index == null ? 12 * 60 : _times[index];
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t == null) return;
    setState(() {
      if (index != null) _times.removeAt(index);
      final minutes = t.hour * 60 + t.minute;
      if (!_times.contains(minutes)) _times.add(minutes);
      _times.sort();
    });
  }

  void _error(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    final l = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    if (_scheduled) {
      if (_times.isEmpty) return _error(l.chooseTimes);
      if (_frequency == Frequency.weekdays && _weekdays.isEmpty) {
        return _error(l.chooseDays);
      }
      if (_end != null && _end!.isBefore(_start)) {
        return _error(l.endBeforeStart);
      }
    }
    final state = context.read<AppState>();
    setState(() => _saving = true);
    await state.repo.saveMedication(
      Medication(
        id: _med?.id,
        profileId: widget.profileId,
        name: _name.text.trim(),
        dosage: _dosage.text.trim(),
        form: _form,
        photo: _photo,
        stock: _trackStock ? _number(_stock.text) : null,
        alertThreshold: _trackStock ? _number(_threshold.text) : null,
        unitsPerDose: _trackStock ? _number(_perDose.text)! : 1,
      ),
      !_scheduled
          ? null
          : Schedule(
              medicationId: _med?.id ?? 0,
              frequency: _frequency,
              times: _frequency == Frequency.everyXHours
                  ? [_times.first]
                  : _times,
              weekdays: _frequency == Frequency.weekdays ? _weekdays : {},
              intervalHours: _frequency == Frequency.everyXHours
                  ? int.parse(_interval.text)
                  : null,
              startDate: _start,
              endDate: _end,
              mealRule: _meal,
              validFrom: DateTime.now(),
            ),
    );
    await state.refresh();
    await state.askPermissions();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final state = context.read<AppState>();
    if (!await confirm(context, context.l10n.deleteMedConfirm(_med!.name))) {
      return;
    }
    await state.repo.deleteMedication(_med.id!);
    await state.refresh();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const gap = SizedBox(height: 16);
    String? requiredText(String? v) =>
        v == null || v.trim().isEmpty ? l.required : null;
    String? requiredNumber(String? v) =>
        _number(v ?? '') == null ? l.invalidNumber : null;
    const numeric = TextInputType.numberWithOptions(decimal: true);

    return Scaffold(
      appBar: AppBar(
        title: Text(_med == null ? l.addMed : l.editMed),
        actions: [
          if (_med != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.medName),
                validator: requiredText,
              ),
              gap,
              TextFormField(
                controller: _dosage,
                decoration: InputDecoration(labelText: l.dosage),
              ),
              gap,
              DropdownButtonFormField<MedForm>(
                initialValue: _form,
                decoration: InputDecoration(labelText: l.form),
                items: [
                  for (final f in MedForm.values)
                    DropdownMenuItem(value: f, child: Text(formLabel(l, f))),
                ],
                onChanged: (v) => _form = v!,
              ),
              SectionTitle(l.photo),
              if (_photo != null) Image.memory(_photo!, height: 160),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: Text(l.camera),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: Text(l.gallery),
                  ),
                  if (_photo != null)
                    TextButton(
                      onPressed: () => setState(() => _photo = null),
                      child: Text(l.removePhoto),
                    ),
                ],
              ),
              gap,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.scheduled),
                value: _scheduled,
                onChanged: (v) => setState(() => _scheduled = v),
              ),
              if (_scheduled) ...[
                DropdownButtonFormField<Frequency>(
                  initialValue: _frequency,
                  decoration: InputDecoration(labelText: l.frequency),
                  items: [
                    DropdownMenuItem(
                      value: Frequency.daily,
                      child: Text(l.daily),
                    ),
                    DropdownMenuItem(
                      value: Frequency.weekdays,
                      child: Text(l.weekdays),
                    ),
                    DropdownMenuItem(
                      value: Frequency.everyXHours,
                      child: Text(l.everyX),
                    ),
                  ],
                  onChanged: (v) => setState(() => _frequency = v!),
                ),
                gap,
                if (_frequency == Frequency.weekdays) ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var d = 1; d <= 7; d++)
                        FilterChip(
                          // Le 1er janvier 2024 était un lundi.
                          label: Text(
                            DateFormat.E('fr').format(DateTime(2024, 1, d)),
                          ),
                          selected: _weekdays.contains(d),
                          onSelected: (on) => setState(
                            () => on ? _weekdays.add(d) : _weekdays.remove(d),
                          ),
                        ),
                    ],
                  ),
                  gap,
                ],
                if (_frequency == Frequency.everyXHours) ...[
                  TextFormField(
                    controller: _interval,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.intervalHours),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 1 || n > 168
                          ? l.invalidNumber
                          : null;
                    },
                  ),
                  gap,
                ],
                Text(
                  _frequency == Frequency.everyXHours ? l.firstTime : l.times,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (
                      var i = 0;
                      i <
                          (_frequency == Frequency.everyXHours
                              ? 1
                              : _times.length);
                      i++
                    )
                      if (i < _times.length)
                        InputChip(
                          label: Text(
                            formatTime(
                              DateTime(
                                2024,
                                1,
                                1,
                                _times[i] ~/ 60,
                                _times[i] % 60,
                              ),
                            ),
                          ),
                          onPressed: () => _pickTime(i),
                          onDeleted:
                              _times.length > 1 &&
                                  _frequency != Frequency.everyXHours
                              ? () => setState(() => _times.removeAt(i))
                              : null,
                        ),
                    if (_frequency != Frequency.everyXHours)
                      ActionChip(
                        avatar: const Icon(Icons.add),
                        label: Text(l.addTime),
                        onPressed: _pickTime,
                      ),
                  ],
                ),
                gap,
                DateField(
                  label: l.startDate,
                  value: _start,
                  onChanged: (d) => setState(() => _start = d),
                ),
                gap,
                DateField(
                  label: l.endDate,
                  value: _end,
                  first: _start,
                  emptyText: l.noEnd,
                  onChanged: (d) => setState(() => _end = d),
                  onClear: () => setState(() => _end = null),
                ),
                gap,
                DropdownButtonFormField<MealRule>(
                  initialValue: _meal,
                  decoration: InputDecoration(labelText: l.mealRule),
                  items: [
                    for (final r in MealRule.values)
                      DropdownMenuItem(value: r, child: Text(mealLabel(l, r))),
                  ],
                  onChanged: (v) => _meal = v!,
                ),
              ],
              gap,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.trackStock),
                value: _trackStock,
                onChanged: (v) => setState(() => _trackStock = v),
              ),
              if (_trackStock) ...[
                TextFormField(
                  controller: _stock,
                  keyboardType: numeric,
                  decoration: InputDecoration(labelText: l.stockLeft),
                  validator: requiredNumber,
                ),
                gap,
                TextFormField(
                  controller: _threshold,
                  keyboardType: numeric,
                  decoration: InputDecoration(labelText: l.threshold),
                  validator: requiredNumber,
                ),
                gap,
                TextFormField(
                  controller: _perDose,
                  keyboardType: numeric,
                  decoration: InputDecoration(labelText: l.unitsPerDose),
                  validator: requiredNumber,
                ),
              ],
              gap,
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
