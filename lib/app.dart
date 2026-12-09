import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'state/app_state.dart';
import 'ui/home_screen.dart';
import 'ui/lock_screen.dart';
import 'ui/onboarding_screen.dart';

/// Absence au-delà de laquelle le code est redemandé. Assez longue pour
/// prendre la photo d'une boîte sans être verrouillé.
const _lockAfter = Duration(minutes: 1);

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF00574B),
        contrastLevel: 0.5,
      )
      // Fond d'alerte clair : le texte noir y reste très lisible.
      .copyWith(
        errorContainer: const Color(0xFFFFDAD6),
        onErrorContainer: const Color(0xFF410002),
      );
  const button = Size(64, 52);
  return ThemeData(
    colorScheme: scheme,
    visualDensity: VisualDensity.standard,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: button),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: button),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: button),
    ),
  );
}

class MedicationApp extends StatefulWidget {
  const MedicationApp({super.key, required this.locked});

  /// Vrai si un code PIN protège l'accès au lancement.
  final bool locked;

  @override
  State<MedicationApp> createState() => _MedicationAppState();
}

class _MedicationAppState extends State<MedicationApp>
    with WidgetsBindingObserver {
  late bool _locked = widget.locked;
  DateTime? _leftAt;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startClock();
    final state = context.read<AppState>();
    state.checkPermissions();
    state.syncNotifications();
  }

  /// Fait passer les prises « en retard » sans action de l'utilisateur.
  void _startClock() {
    _clock?.cancel();
    _clock = Timer.periodic(
      const Duration(minutes: 1),
      (_) => context.read<AppState>().reload(),
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final state = context.read<AppState>();
    if (lifecycle == AppLifecycleState.paused) {
      _leftAt = DateTime.now();
      _clock?.cancel();
    } else if (lifecycle == AppLifecycleState.resumed) {
      _resume(state);
    }
  }

  Future<void> _resume(AppState state) async {
    final away = _leftAt == null
        ? Duration.zero
        : DateTime.now().difference(_leftAt!);
    _leftAt = null;
    if (away >= _lockAfter && await state.security.hasPin() && mounted) {
      setState(() => _locked = true);
    }
    _startClock();
    await state.settings.reload();
    await state.refresh();
    await state.checkPermissions();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        // La taille choisie dans l'application s'ajoute à celle du système.
        final system = media.textScaler.scale(14) / 14;
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(system * state.settings.textScale),
          ),
          child: Stack(
            children: [
              Offstage(offstage: _locked, child: child),
              if (_locked)
                LockScreen(onUnlocked: () => setState(() => _locked = false)),
            ],
          ),
        );
      },
      home: state.settings.accepted && state.profiles.isNotEmpty
          ? const HomeScreen()
          : const OnboardingScreen(),
    );
  }
}
