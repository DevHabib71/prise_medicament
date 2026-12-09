import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/database.dart';
import '../data/repository.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../ui/labels.dart';
import 'intake_actions.dart';
import 'settings.dart';

const changePortName = 'prises_modifiees';

const _followUp = Duration(minutes: 10);
const _snooze = Duration(minutes: 15);

// Plages d'identifiants : une prise utilise id*2 (rappel) et id*2+1 (relance).
const _appointmentBase = 1500000000;
const _stockBase = 1600000000;
const _windowId = 1999999999;
const _testId = 1999999998;

const _category = 'prise';
const _actionTaken = 'taken';
const _actionPostpone = 'postpone';
const _actionSkip = 'skip';

/// Bouton d'une notification touché alors que l'application est fermée ou en
/// arrière-plan.
@pragma('vm:entry-point')
Future<void> onBackgroundNotification(NotificationResponse response) async {
  DartPluginRegistrant.ensureInitialized();
  WidgetsFlutterBinding.ensureInitialized();
  final repo = Repository(await openAppDatabase());
  final notifications = NotificationService();
  await notifications.init();
  await handleResponse(response, repo, notifications, await Settings.load());
  IsolateNameServer.lookupPortByName(changePortName)?.send(null);
}

Future<void> handleResponse(
  NotificationResponse response,
  Repository repo,
  NotificationService notifications,
  Settings settings,
) async {
  final id = int.tryParse(response.payload ?? '');
  if (id == null) return;
  final status = switch (response.actionId) {
    _actionTaken => IntakeStatus.taken,
    _actionPostpone => IntakeStatus.postponed,
    _actionSkip => IntakeStatus.skipped,
    _ => null,
  };
  if (status == null) return;
  await applyStatus(
    repo,
    notifications,
    settings,
    id,
    status,
    postponedTo: status == IntakeStatus.postponed
        ? DateTime.now().add(_snooze)
        : null,
  );
}

/// Rappels locaux. Le système les restaure après un redémarrage du téléphone.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('fr'));

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init({void Function(NotificationResponse)? onResponse}) async {
    await initializeDateFormatting('fr');
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Fuseau inconnu : UTC. Les rappels sont des instants absolus, ils
      // sonnent donc quand même à la bonne heure.
    }
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            DarwinNotificationCategory(
              _category,
              actions: [
                DarwinNotificationAction.plain(_actionTaken, l10n.actionTaken),
                DarwinNotificationAction.plain(
                  _actionPostpone,
                  l10n.actionPostpone,
                ),
                DarwinNotificationAction.plain(_actionSkip, l10n.actionSkip),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: onResponse,
      onDidReceiveBackgroundNotificationResponse: onBackgroundNotification,
    );
  }

  Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      await _android?.requestNotificationsPermission();
      if (!(await _android?.canScheduleExactNotifications() ?? true)) {
        await _android?.requestExactAlarmsPermission();
      }
    } else {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  /// Faux si Android bloque les notifications ou les alarmes exactes.
  Future<bool> permissionsOk() async {
    if (!Platform.isAndroid) return true;
    return (await _android?.areNotificationsEnabled() ?? true) &&
        (await _android?.canScheduleExactNotifications() ?? true);
  }

  NotificationDetails _details(Settings s, {bool actions = false}) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          // Le son d'un canal Android est figé : un canal par combinaison.
          'rappels_${s.sound ? 1 : 0}${s.vibration ? 1 : 0}',
          l10n.channelName,
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.private,
          playSound: s.sound,
          enableVibration: s.vibration,
          actions: actions
              ? [
                  AndroidNotificationAction(_actionTaken, l10n.actionTaken),
                  AndroidNotificationAction(
                    _actionPostpone,
                    l10n.actionPostpone,
                  ),
                  AndroidNotificationAction(_actionSkip, l10n.actionSkip),
                ]
              : null,
        ),
        iOS: DarwinNotificationDetails(
          presentSound: s.sound,
          categoryIdentifier: actions ? _category : null,
        ),
      );

  Future<AndroidScheduleMode> _mode() async =>
      (Platform.isAndroid &&
          !(await _android?.canScheduleExactNotifications() ?? false))
      ? AndroidScheduleMode.inexactAllowWhileIdle
      : AndroidScheduleMode.exactAllowWhileIdle;

  Future<void> _schedule(
    int id,
    DateTime at,
    String title,
    String body,
    NotificationDetails details,
    AndroidScheduleMode mode, {
    String? payload,
  }) async {
    if (!at.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: details,
      androidScheduleMode: mode,
      payload: payload,
    );
  }

  Future<void> scheduleIntake(
    Intake i,
    Settings s, {
    AndroidScheduleMode? mode,
  }) async {
    mode ??= await _mode();
    final title = s.hideNames
        ? l10n.reminderTitle
        : '${i.medicationName} ${i.dosage}'.trim();
    final body = s.hideNames
        ? l10n.reminderGeneric
        : [
            i.profileName,
            DateFormat.Hm('fr').format(i.dueAt),
            if (i.mealRule != MealRule.none) mealLabel(l10n, i.mealRule),
          ].join(' • ');
    final details = _details(s, actions: true);
    await _schedule(
      i.id * 2,
      i.dueAt,
      title,
      body,
      details,
      mode,
      payload: '${i.id}',
    );
    await _schedule(
      i.id * 2 + 1,
      i.dueAt.add(_followUp),
      l10n.reminderAgain,
      s.hideNames ? l10n.reminderGeneric : title,
      details,
      mode,
      payload: '${i.id}',
    );
  }

  /// Retire le rappel et la relance d'une prise, affichés ou programmés.
  Future<void> cancelIntake(int intakeId) async {
    await _plugin.cancel(id: intakeId * 2);
    await _plugin.cancel(id: intakeId * 2 + 1);
  }

  Future<void> showLowStock(Medication med, Settings s) => _plugin.show(
    id: _stockBase + med.id!,
    title: l10n.stockAlertTitle,
    body: s.hideNames ? l10n.reminderGeneric : l10n.stockAlertBody(med.name),
    notificationDetails: _details(s),
  );

  Future<void> showTest(Settings s) => _plugin.show(
    id: _testId,
    title: l10n.appTitle,
    body: l10n.testBody,
    notificationDetails: _details(s),
  );

  /// Reprogramme tous les rappels à venir. Le nombre d'alarmes est limité par
  /// le système (64 sur iOS), d'où une fenêtre glissante renouvelée à chaque
  /// ouverture de l'application.
  Future<void> syncAll(Repository repo, Settings s) async {
    await _plugin.cancelAllPendingNotifications();
    final now = DateTime.now();
    final mode = await _mode();

    final appointments = (await repo.appointments())
        .where((a) => _eveOf(a).isAfter(now))
        .take(10)
        .toList();
    for (final a in appointments) {
      await _schedule(
        _appointmentBase + a.id!,
        _eveOf(a),
        l10n.appointmentTitle,
        s.hideNames
            ? l10n.reminderGeneric
            : l10n.appointmentBody(
                a.doctor,
                DateFormat.Hm('fr').format(a.dateTime),
              ),
        _details(s),
        mode,
      );
    }

    final horizon = now.add(const Duration(days: 31));
    final open = (await repo.intakes(
      now.subtract(const Duration(days: 1)),
      horizon,
    )).where((i) => i.isOpen && i.dueAt.add(_followUp).isAfter(now)).toList();
    // Deux notifications par prise.
    final limit = Platform.isIOS ? (63 - appointments.length) ~/ 2 : 100;
    for (final i in open.take(limit)) {
      await scheduleIntake(i, s, mode: mode);
    }

    final truncated = open.length > limit;
    if (open.isNotEmpty &&
        (truncated ||
            open.last.dueAt.isAfter(
              horizon.subtract(const Duration(days: 3)),
            ))) {
      final last = truncated ? open[limit - 1] : open.last;
      await _schedule(
        _windowId,
        last.dueAt.add(const Duration(minutes: 30)),
        l10n.refillWindowTitle,
        l10n.refillWindowBody,
        _details(s),
        mode,
      );
    }
  }

  /// La veille du rendez-vous à 18 h.
  DateTime _eveOf(Appointment a) =>
      DateTime(a.dateTime.year, a.dateTime.month, a.dateTime.day - 1, 18);
}

/// Navigateur : pas de rappels programmés, l'application ne fait rien.
class NoNotifications extends NotificationService {
  @override
  Future<void> init({void Function(NotificationResponse)? onResponse}) =>
      initializeDateFormatting('fr');
  @override
  Future<void> requestPermissions() async {}
  @override
  Future<bool> permissionsOk() async => true;
  @override
  Future<void> scheduleIntake(
    Intake i,
    Settings s, {
    AndroidScheduleMode? mode,
  }) async {}
  @override
  Future<void> cancelIntake(int intakeId) async {}
  @override
  Future<void> showLowStock(Medication med, Settings s) async {}
  @override
  Future<void> showTest(Settings s) async {}
  @override
  Future<void> syncAll(Repository repo, Settings s) async {}
}
