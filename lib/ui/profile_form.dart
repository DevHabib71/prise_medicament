import 'package:flutter/material.dart';

import '../models/models.dart';
import 'common.dart';

/// Nom et date de naissance ; appelle [onSubmit] quand tout est valide.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    this.profile,
    required this.submitLabel,
    required this.onSubmit,
  });

  final Profile? profile;
  final String submitLabel;
  final Future<void> Function(Profile) onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final _name = TextEditingController(text: widget.profile?.name);
  late DateTime? _birth = widget.profile?.birthDate;
  bool _showErrors = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty || _birth == null) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _busy = true);
    await widget.onSubmit(
      Profile(id: widget.profile?.id, name: name, birthDate: _birth!),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l.name,
            errorText: _showErrors && _name.text.trim().isEmpty
                ? l.required
                : null,
          ),
        ),
        const SizedBox(height: 16),
        DateField(
          label: l.birthDate,
          value: _birth,
          last: DateTime.now(),
          onChanged: (d) => setState(() => _birth = d),
        ),
        if (_showErrors && _birth == null)
          Text(
            l.required,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}
