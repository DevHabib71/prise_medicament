// Affiche chaque écran à la taille d'un petit téléphone : une erreur de mise
// en page fait échouer le test. Pour régénérer les maquettes :
//   flutter test test/screens_test.dart --dart-define=CAPTURE=true
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prise_medicament/app.dart';
import 'package:prise_medicament/data/repository.dart';
import 'package:prise_medicament/data/schema.dart';
import 'package:prise_medicament/l10n/app_localizations.dart';
import 'package:prise_medicament/models/models.dart';
import 'package:prise_medicament/services/notification_service.dart';
import 'package:prise_medicament/services/pdf_service.dart';
import 'package:prise_medicament/services/security_service.dart';
import 'package:prise_medicament/services/settings.dart';
import 'package:prise_medicament/state/app_state.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const capture = bool.fromEnvironment('CAPTURE');

class FakeNotifications extends NotificationService {
  @override
  Future<void> syncAll(Repository repo, Settings s) async {}
  @override
  Future<bool> permissionsOk() async => true;
}

class FakeSecurity extends SecurityService {
  @override
  Future<bool> hasPin() async => false;
  @override
  Future<bool> canUseBiometrics() async => false;
}

Future<void> loadFonts() async {
  Future<ByteData> file(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  final roboto = FontLoader('Roboto')
    ..addFont(file('assets/fonts/roboto-regular.ttf'))
    ..addFont(file('assets/fonts/roboto-bold.ttf'));
  await roboto.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      file(
        '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      ),
    );
  await icons.load();
}

Future<AppState> buildState({required bool filled, double scale = 1}) async {
  SharedPreferences.setMockInitialValues({
    'accepted': filled,
    'textScale': scale,
  });
  final db = await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: schemaVersion,
      onConfigure: configureDatabase,
      onCreate: createSchema,
      singleInstance: false,
    ),
  );
  final repo = Repository(db);
  if (filled) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day - 20);
    final id = await repo.saveProfile(
      Profile(name: 'Awa Traoré', birthDate: DateTime(1952, 4, 12)),
    );
    Future<void> add(
      String name,
      String dosage,
      List<int> times,
      MealRule meal,
      double stock,
    ) => repo.saveMedication(
      Medication(
        profileId: id,
        name: name,
        dosage: dosage,
        stock: stock,
        alertThreshold: 10,
      ),
      Schedule(
        medicationId: 0,
        frequency: Frequency.daily,
        times: times,
        startDate: start,
        mealRule: meal,
        validFrom: start,
      ),
      now: start,
    );
    await add('Metformine', '500 mg', [8 * 60, 20 * 60], MealRule.during, 42);
    await add('Amlodipine', '5 mg', [9 * 60], MealRule.none, 8);
    await repo.generateIntakes(now: start, horizon: const Duration(days: 40));
    var n = 0;
    for (final i in await repo.intakes(start, now)) {
      if (++n % 7 != 0 && dayOf(i.scheduledAt) != dayOf(now)) {
        await repo.setStatus(i.id, IntakeStatus.taken, now: i.scheduledAt);
      }
    }
    await repo.addStock(1, 40);
    await repo.saveAppointment(
      Appointment(
        profileId: id,
        doctor: 'Dr Coulibaly',
        dateTime: DateTime(now.year, now.month, now.day + 5, 10, 30),
        place: 'Centre de santé',
      ),
    );
  }
  final state = AppState(
    repo,
    FakeNotifications(),
    await Settings.load(),
    FakeSecurity(),
  );
  await state.reload();
  return state;
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await initializeDateFormatting('fr');
  });

  final boundary = GlobalKey();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settle(tester);
    expect(tester.takeException(), isNull, reason: name);
    if (!capture) return;
    await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/maquettes/$name.png')
          .create(recursive: true)
          .then((f) => f.writeAsBytes(png!.buffer.asUint8List()));
    });
  }

  Future<void> start(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(720, 1480);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: ChangeNotifierProvider.value(
          value: state,
          child: const MedicationApp(locked: false),
        ),
      ),
    );
    await settle(tester);
  }

  /// Parcourt les écrans principaux.
  Future<void> tour(WidgetTester tester, double scale, String suffix) async {
    await tester.runAsync(loadFonts);
    final state = (await tester.runAsync(
      () => buildState(filled: true, scale: scale),
    ))!;
    await start(tester, state);
    await shot(tester, '2-tableau-de-bord$suffix');

    Finder tab(IconData icon) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(icon),
    );
    await tester.tap(tab(Icons.medication));
    await shot(tester, '3-medicaments$suffix');
    await tester.tap(find.byType(FloatingActionButton));
    await shot(tester, '4-formulaire$suffix');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(tab(Icons.bar_chart));
    await shot(tester, '5-historique$suffix');
    await tester.tap(tab(Icons.inventory_2));
    await shot(tester, '6-stock$suffix');
    await tester.tap(find.byIcon(Icons.event));
    await shot(tester, '8-rendez-vous$suffix');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.settings));
    await shot(tester, '7-parametres$suffix');

    // Arrête l'horloge de l'application.
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('premier lancement', (tester) async {
    await tester.runAsync(loadFonts);
    final state = (await tester.runAsync(() => buildState(filled: false)))!;
    await start(tester, state);
    await shot(tester, '1-accueil');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('écrans en taille normale', (tester) => tour(tester, 1, ''));

  testWidgets(
    'écrans avec le plus grand texte',
    (tester) => tour(tester, 1.6, '-grand-texte'),
  );

  testWidgets('export PDF', (tester) async {
    await tester.runAsync(() async {
      final state = await buildState(filled: true);
      final now = DateTime.now();
      final from = now.subtract(const Duration(days: 30));
      final bytes = await buildHistoryPdf(
        l10n: lookupAppLocalizations(const Locale('fr')),
        profile: state.profile!,
        intakes: await state.repo.intakes(from, now),
        from: from,
        now: now,
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
