import 'package:flutter/foundation.dart';

import '../data/repository.dart';
import '../models/models.dart';
import '../services/intake_actions.dart';
import '../services/notification_service.dart';
import '../services/security_service.dart';
import '../services/settings.dart';

class AppState extends ChangeNotifier {
  AppState(this.repo, this.notifications, this.settings, this.security);

  final Repository repo;
  final NotificationService notifications;
  final Settings settings;
  final SecurityService security;

  List<Profile> profiles = [];
  Profile? profile;
  List<Medication> medications = [];

  /// Prises du profil courant, d'avant-hier à la semaine prochaine.
  List<Intake> intakes = [];
  List<Appointment> appointments = [];
  bool permissionsOk = true;

  /// Change à chaque rechargement ; les écrans d'historique s'y abonnent.
  int revision = 0;

  Future<void> _syncQueue = Future.value();

  Future<void> reload() async {
    await repo.generateIntakes();
    profiles = await repo.profiles();
    profile =
        profiles.where((p) => p.id == settings.profileId).firstOrNull ??
        profiles.firstOrNull;
    final id = profile?.id;
    if (id == null) {
      medications = [];
      intakes = [];
      appointments = [];
    } else {
      final today = dayOf(DateTime.now());
      medications = await repo.medications(id);
      intakes = await repo.intakes(
        DateTime(today.year, today.month, today.day - 2),
        DateTime(today.year, today.month, today.day + 8),
        profileId: id,
      );
      appointments = await repo.appointments(profileId: id);
    }
    revision++;
    notifyListeners();
  }

  /// Reprogramme les rappels sans bloquer l'interface.
  void syncNotifications() {
    _syncQueue = _syncQueue
        .then((_) => notifications.syncAll(repo, settings))
        .catchError((Object e) => debugPrint('Rappels : $e'));
  }

  /// Recharge les données puis reprogramme les rappels.
  Future<void> refresh() async {
    await reload();
    syncNotifications();
  }

  Future<void> checkPermissions() async {
    final ok = await notifications.permissionsOk();
    if (ok != permissionsOk) {
      permissionsOk = ok;
      notifyListeners();
    }
  }

  Future<void> askPermissions() async {
    await notifications.requestPermissions();
    await checkPermissions();
    syncNotifications();
  }

  Future<void> selectProfile(int id) async {
    settings.profileId = id;
    await reload();
  }

  Future<void> setStatus(
    Intake intake,
    IntakeStatus status, {
    DateTime? postponedTo,
  }) async {
    final change = await repo.setStatus(
      intake.id,
      status,
      postponedTo: postponedTo,
    );
    // Les rappels sont ajustés après une éventuelle reprogrammation en cours,
    // pour qu'elle ne recrée pas celui que l'on annule.
    _syncQueue = _syncQueue
        .then(
          (_) =>
              updateReminders(repo, notifications, settings, intake.id, change),
        )
        .catchError((Object e) => debugPrint('Prise : $e'));
    await reload();
  }

  void settingsChanged({bool reschedule = false}) {
    notifyListeners();
    if (reschedule) syncNotifications();
  }
}
