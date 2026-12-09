import 'package:flutter_test/flutter_test.dart';
import 'package:prise_medicament/data/repository.dart';
import 'package:prise_medicament/data/schema.dart';
import 'package:prise_medicament/models/models.dart';
import 'package:prise_medicament/services/schedule_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Schedule schedule({
  int medicationId = 0,
  Frequency frequency = Frequency.daily,
  List<int> times = const [8 * 60, 20 * 60],
  Set<int> weekdays = const {},
  int? every,
  DateTime? start,
  DateTime? end,
}) => Schedule(
  medicationId: medicationId,
  frequency: frequency,
  times: times,
  weekdays: weekdays,
  intervalHours: every,
  startDate: start ?? DateTime(2026, 3, 1),
  endDate: end,
  validFrom: start ?? DateTime(2026, 3, 1),
);

void main() {
  group('calcul des prises', () {
    test('tous les jours, date de fin incluse', () {
      final d = occurrences(
        schedule(end: DateTime(2026, 3, 2)),
        DateTime(2026, 1, 1),
        DateTime(2026, 12, 31),
      );
      expect(d, [
        DateTime(2026, 3, 1, 8),
        DateTime(2026, 3, 1, 20),
        DateTime(2026, 3, 2, 8),
        DateTime(2026, 3, 2, 20),
      ]);
    });

    test('certains jours', () {
      final d = occurrences(
        schedule(
          frequency: Frequency.weekdays,
          times: [9 * 60],
          weekdays: {DateTime.monday, DateTime.friday},
        ),
        DateTime(2026, 3, 1),
        DateTime(2026, 3, 10),
      );
      expect(d.map((x) => x.day), [2, 6, 9]);
    });

    test('toutes les X heures, en traversant les jours', () {
      final s = schedule(
        frequency: Frequency.everyXHours,
        times: [22 * 60],
        every: 8,
      );
      expect(occurrences(s, DateTime(2026, 3, 2), DateTime(2026, 3, 2, 23)), [
        DateTime(2026, 3, 2, 6),
        DateTime(2026, 3, 2, 14),
        DateTime(2026, 3, 2, 22),
      ]);
    });
  });

  group('base de données', () {
    late Repository repo;
    late int profileId;
    final created = DateTime(2026, 3, 1, 7);

    setUpAll(sqfliteFfiInit);

    setUp(() async {
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          onConfigure: configureDatabase,
          onCreate: createSchema,
          singleInstance: false,
        ),
      );
      repo = Repository(db);
      profileId = await repo.saveProfile(
        Profile(name: 'Awa', birthDate: DateTime(1950, 5, 4)),
      );
    });

    tearDown(() => repo.db.close());

    Future<int> addMed({double? stock, double? threshold, Schedule? s}) =>
        repo.saveMedication(
          Medication(
            profileId: profileId,
            name: 'Paracétamol',
            stock: stock,
            alertThreshold: threshold,
          ),
          s ?? schedule(),
          now: created,
        );

    Future<List<Intake>> day1() =>
        repo.intakes(DateTime(2026, 3, 1), DateTime(2026, 3, 2));

    Future<double?> stock() async =>
        (await repo.medications(profileId)).single.stock;

    test('la génération est idempotente', () async {
      await addMed();
      await repo.generateIntakes(now: created);
      await repo.generateIntakes(now: created);
      expect(await day1(), hasLength(2));
    });

    test('aucune prise avant la création', () async {
      await addMed();
      await repo.generateIntakes(now: created);
      await repo.saveMedication(
        Medication(profileId: profileId, name: 'B'),
        schedule(),
        now: DateTime(2026, 3, 1, 12),
      );
      await repo.generateIntakes(now: DateTime(2026, 3, 1, 12));
      final b = (await day1()).where((i) => i.medicationName == 'B');
      expect(b.single.scheduledAt.hour, 20);
    });

    test(
      'valider décompte le stock une seule fois, annuler le restaure',
      () async {
        await addMed(stock: 3, threshold: 2);
        await repo.generateIntakes(now: created);
        final id = (await day1()).first.id;

        final first = await repo.setStatus(id, IntakeStatus.taken);
        expect(first.lowStockReached, isNotNull);
        expect(await stock(), 2);

        final second = await repo.setStatus(id, IntakeStatus.taken);
        expect(second.changed, isFalse);
        expect(await stock(), 2);

        final postpone = await repo.setStatus(
          id,
          IntakeStatus.postponed,
          postponedTo: DateTime(2026, 3, 1, 9),
        );
        expect(postpone.changed, isFalse);

        await repo.setStatus(id, IntakeStatus.pending);
        expect(await stock(), 3);
      },
    );

    test(
      'un stock vide reste à zéro et l\'annulation n\'invente rien',
      () async {
        await addMed(stock: 0);
        await repo.generateIntakes(now: created);
        final id = (await day1()).first.id;
        await repo.setStatus(id, IntakeStatus.taken);
        await repo.setStatus(id, IntakeStatus.skipped);
        expect(await stock(), 0);
      },
    );

    test('modifier les horaires garde l\'historique', () async {
      final medId = await addMed();
      await repo.generateIntakes(now: created);
      await repo.setStatus((await day1()).first.id, IntakeStatus.taken);

      final noon = DateTime(2026, 3, 1, 12);
      await repo.saveMedication(
        Medication(id: medId, profileId: profileId, name: 'Paracétamol'),
        schedule(times: [13 * 60]),
        now: noon,
      );
      await repo.generateIntakes(now: noon);

      final list = await day1();
      expect(list.map((i) => i.scheduledAt.hour), [8, 13]);
      expect(list.first.status, IntakeStatus.taken);
    });

    test('supprimer un profil supprime tout ce qui lui appartient', () async {
      await addMed();
      await repo.generateIntakes(now: created);
      await repo.deleteProfile(profileId);
      expect(await day1(), isEmpty);
      expect(await repo.db.query('prise'), isEmpty);
    });

    test('observance', () async {
      await addMed();
      await repo.generateIntakes(now: created);
      await repo.setStatus((await day1()).first.id, IntakeStatus.taken);
      final a = adherenceOf(await day1(), DateTime(2026, 3, 2));
      expect(a.percent, 50);
      expect(adherenceOf(const [], created).percent, isNull);
    });
  });
}
