import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import 'common.dart';
import 'lock_screen.dart';
import 'profile_form.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _hasPin = false;
  bool _canBiometrics = false;

  @override
  void initState() {
    super.initState();
    _loadSecurity();
  }

  Future<void> _loadSecurity() async {
    final security = context.read<AppState>().security;
    final pin = await security.hasPin();
    final bio = await security.canUseBiometrics();
    if (mounted) {
      setState(() {
        _hasPin = pin;
        _canBiometrics = bio;
      });
    }
  }

  Future<void> _editProfile([Profile? profile]) async {
    final state = context.read<AppState>();
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text(profile == null ? c.l10n.addProfile : c.l10n.editProfile),
        content: SizedBox(
          width: 400,
          child: ProfileForm(
            profile: profile,
            submitLabel: c.l10n.save,
            onSubmit: (p) async {
              final id = await state.repo.saveProfile(p);
              if (profile == null) state.settings.profileId = id;
              await state.refresh();
              if (c.mounted) Navigator.pop(c);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _deleteProfile(Profile p) async {
    final state = context.read<AppState>();
    if (state.profiles.length == 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.lastProfile)));
      return;
    }
    if (!await confirm(context, context.l10n.deleteProfileConfirm(p.name))) {
      return;
    }
    await state.repo.deleteProfile(p.id!);
    await state.refresh();
  }

  Future<void> _setPin() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SetPinScreen()),
    );
    await _loadSecurity();
  }

  Future<void> _removePin() async {
    final state = context.read<AppState>();
    await state.security.removePin();
    state.settings.biometrics = false;
    await _loadSecurity();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final settings = state.settings;
    final l = context.l10n;

    void toggle(void Function() change) {
      change();
      state.settingsChanged(reschedule: true);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SectionTitle(l.profiles),
          for (final p in state.profiles)
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(p.name),
              subtitle: Text(formatDate(p.birthDate)),
              onTap: () => _editProfile(p),
              trailing: IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete),
                onPressed: () => _deleteProfile(p),
              ),
            ),
          TextButton.icon(
            onPressed: _editProfile,
            icon: const Icon(Icons.person_add),
            label: Text(l.addProfile),
          ),
          SectionTitle(l.security),
          SwitchListTile(
            title: Text(l.pinLock),
            value: _hasPin,
            onChanged: (on) => on ? _setPin() : _removePin(),
          ),
          if (_hasPin) ...[
            ListTile(title: Text(l.changePin), onTap: _setPin),
            if (_canBiometrics)
              SwitchListTile(
                title: Text(l.biometrics),
                value: settings.biometrics,
                onChanged: (on) async {
                  if (on &&
                      !await state.security.authenticate(l.unlockReason)) {
                    return;
                  }
                  settings.biometrics = on;
                  state.settingsChanged();
                },
              ),
          ],
          SectionTitle(l.display),
          Text(l.textSize),
          Slider(
            value: settings.textScale,
            min: 1,
            max: 1.6,
            divisions: 4,
            label: '${(settings.textScale * 100).round()} %',
            onChanged: (v) {
              settings.textScale = v;
              state.settingsChanged();
            },
          ),
          SectionTitle(l.notifications),
          SwitchListTile(
            title: Text(l.sound),
            value: settings.sound,
            onChanged: (v) => toggle(() => settings.sound = v),
          ),
          SwitchListTile(
            title: Text(l.vibration),
            value: settings.vibration,
            onChanged: (v) => toggle(() => settings.vibration = v),
          ),
          SwitchListTile(
            title: Text(l.hideNames),
            value: settings.hideNames,
            onChanged: (v) => toggle(() => settings.hideNames = v),
          ),
          OutlinedButton(
            onPressed: () async {
              await state.askPermissions();
              await state.notifications.showTest(settings);
            },
            child: Text(l.testNotification),
          ),
          SectionTitle(l.about),
          Text(l.disclaimer),
        ],
      ),
    );
  }
}
