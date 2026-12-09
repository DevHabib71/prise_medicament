import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'common.dart';

/// Pavé numérique à gros boutons pour saisir 4 chiffres.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onPin,
    this.onBiometrics,
  });

  final String title;

  /// Renvoie un message d'erreur, ou `null` si le code est accepté.
  final Future<String?> Function(String) onPin;
  final VoidCallback? onBiometrics;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  String? _error;
  bool _busy = false;

  Future<void> _press(String digit) async {
    if (_busy || _pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length < 4) return;
    _busy = true;
    final error = await widget.onPin(_pin);
    _busy = false;
    if (mounted) {
      setState(() {
        _pin = '';
        _error = error;
      });
    }
  }

  Widget _key(Widget child, VoidCallback? onPressed) => Padding(
    padding: const EdgeInsets.all(6),
    child: SizedBox(
      width: 84,
      height: 72,
      child: onPressed == null
          ? null
          : OutlinedButton(
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onPressed,
              child: FittedBox(child: child),
            ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget digit(int n) => _key(
      Text('$n', style: const TextStyle(fontSize: 28)),
      () => _press('$n'),
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              '●' * _pin.length + '○' * (4 - _pin.length),
              style: const TextStyle(fontSize: 32, letterSpacing: 8),
            ),
            SizedBox(
              height: 56,
              child: Center(
                child: Text(
                  _error ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ),
            for (var row = 0; row < 3; row++)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [for (var i = 1; i <= 3; i++) digit(row * 3 + i)],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _key(
                  const Icon(Icons.fingerprint, size: 32),
                  widget.onBiometrics,
                ),
                digit(0),
                _key(const Icon(Icons.backspace), () {
                  if (_pin.isNotEmpty) {
                    setState(() => _pin = _pin.substring(0, _pin.length - 1));
                  }
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  // Conservés entre deux affichages pour qu'on ne contourne pas l'attente.
  static int _failures = 0;
  static DateTime _blockedUntil = DateTime(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AppState>().settings.biometrics) {
        _biometrics();
      }
    });
  }

  Future<void> _biometrics() async {
    final ok = await context.read<AppState>().security.authenticate(
      context.l10n.unlockReason,
    );
    if (ok && mounted) widget.onUnlocked();
  }

  Future<String?> _check(String pin) async {
    final l = context.l10n;
    final wait = _blockedUntil.difference(DateTime.now()).inSeconds;
    if (wait > 0) return l.tooManyAttempts(wait);
    if (await context.read<AppState>().security.checkPin(pin)) {
      _failures = 0;
      widget.onUnlocked();
      return null;
    }
    if (++_failures >= 5) {
      _blockedUntil = DateTime.now().add(const Duration(seconds: 30));
      return l.tooManyAttempts(30);
    }
    return l.wrongPin;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PinPad(
        title: context.l10n.enterPin,
        onPin: _check,
        onBiometrics: context.read<AppState>().settings.biometrics
            ? _biometrics
            : null,
      ),
    ),
  );
}

/// Demande un nouveau code deux fois puis l'enregistre.
class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  String? _first;

  Future<String?> _enter(String pin) async {
    final l = context.l10n;
    if (_first == null) {
      setState(() => _first = pin);
      return null;
    }
    if (_first != pin) {
      setState(() => _first = null);
      return l.pinMismatch;
    }
    await context.read<AppState>().security.setPin(pin);
    if (mounted) Navigator.pop(context, true);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.pinLock)),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.all(16), child: Text(l.pinWarning)),
          Expanded(
            child: PinPad(
              title: _first == null ? l.newPin : l.confirmPin,
              onPin: _enter,
            ),
          ),
        ],
      ),
    );
  }
}
