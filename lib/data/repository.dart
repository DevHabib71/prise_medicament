import 'package:sqflite_common/sqlite_api.dart';

import '../models/models.dart';
import '../services/schedule_engine.dart';

/// Résultat d'un changement de statut.
class StatusChange {
  const StatusChange({required this.changed, this.lowStockReached});

  final bool changed;

  /// Médicament dont le stock vient de passer sous le seuil.
  final Medication? lowStockReached;
}

class Repository {
  Repository(this.db);

  final Database db;

  // --- Profils ---

  Future<List<Profile>> profiles() async => (await db.query(
    'utilisateur',
    orderBy: 'id',
  )).map(Profile.fromMap).toList();

  Future<int> saveProfile(Profile p) => _save('utilisateur', p.id, p.toMap());

  Future<void> deleteProfile(int id) =>
      db.delete('utilisateur', where: 'id = ?', whereArgs: [id]);

  // --- Médicaments et planifications ---

  Future<List<Medication>> medications(int profileId) async => (await db.query(
    'medicament',
    where: 'utilisateur_id = ?',
    whereArgs: [profileId],
    orderBy: 'nom COLLATE NOCASE',
  )).map(Medication.fromMap).toList();

  Future<Schedule?> scheduleOf(int medicationId) async {
    final rows = await db.query(
      'planification',
      where: 'medicament_id = ?',
      whereArgs: [medicationId],
      limit: 1,
    );
    return rows.isEmpty ? null : Schedule.fromMap(rows.first);
  }

  /// Enregistre un médicament et sa planification (`null` : aucune prise
  /// régulière). Si les horaires changent, les prises à venir sont recréées ;
  /// l'historique est conservé.
  Future<int> saveMedication(
    Medication med,
    Schedule? schedule, {
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    return db.transaction((tx) async {
      var id = med.id;
      if (id == null) {
        id = await tx.insert('medicament', med.toMap());
      } else {
        await tx.update(
          'medicament',
          med.toMap(),
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      final rows = await tx.query(
        'planification',
        where: 'medicament_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      final old = rows.isEmpty ? null : Schedule.fromMap(rows.first);

      Future<void> dropFuture() => tx.delete(
        'prise',
        where:
            'planification_id = ? AND date_heure_prevue > ? '
            "AND statut IN ('pending', 'postponed')",
        whereArgs: [old!.id, at.millisecondsSinceEpoch],
      );

      if (schedule == null) {
        // « Si besoin » : on arrête la planification sans effacer le passé.
        if (old != null) {
          await dropFuture();
          await tx.update(
            'planification',
            {'heures': '', 'genere_jusqua': null},
            where: 'id = ?',
            whereArgs: [old.id],
          );
        }
        return id;
      }

      final values = schedule.toMap()
        ..['medicament_id'] = id
        ..['id'] = old?.id;
      if (old == null) {
        values['valide_depuis'] = at.millisecondsSinceEpoch;
        values['genere_jusqua'] = null;
        await tx.insert('planification', values);
        return id;
      }
      if (old.sameTiming(schedule)) {
        values['valide_depuis'] = old.validFrom.millisecondsSinceEpoch;
        values['genere_jusqua'] = old.generatedUntil?.millisecondsSinceEpoch;
      } else {
        await dropFuture();
        values['valide_depuis'] = at.millisecondsSinceEpoch;
        values['genere_jusqua'] = null;
      }
      await tx.update(
        'planification',
        values,
        where: 'id = ?',
        whereArgs: [old.id],
      );
      return id;
    });
  }

  Future<void> deleteMedication(int id) =>
      db.delete('medicament', where: 'id = ?', whereArgs: [id]);

  Future<void> addStock(int medicationId, double quantity) => db.rawUpdate(
    'UPDATE medicament SET stock = COALESCE(stock, 0) + ? WHERE id = ?',
    [quantity, medicationId],
  );

  // --- Prises ---

  /// Crée les prises manquantes jusqu'à [now] + [horizon].
  Future<void> generateIntakes({
    DateTime? now,
    Duration horizon = const Duration(days: 31),
  }) async {
    final at = now ?? DateTime.now();
    final until = at.add(horizon);
    final schedules = (await db.query(
      'planification',
    )).map(Schedule.fromMap).toList();
    final batch = db.batch();
    for (final s in schedules) {
      final from =
          s.generatedUntil != null && s.generatedUntil!.isAfter(s.validFrom)
          ? s.generatedUntil!
          : s.validFrom;
      for (final d in occurrences(s, from, until)) {
        batch.insert('prise', {
          'planification_id': s.id,
          'date_heure_prevue': d.millisecondsSinceEpoch,
          'statut': IntakeStatus.pending.name,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      batch.update(
        'planification',
        {'genere_jusqua': until.millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [s.id],
      );
    }
    await batch.commit(noResult: true);
  }

  static const _intakeSelect = '''
    SELECT prise.*, planification.consigne_repas, medicament.id AS medicament_id,
           medicament.nom AS medicament_nom, medicament.dosage,
           utilisateur.id AS utilisateur_id, utilisateur.nom AS utilisateur_nom
    FROM prise
    JOIN planification ON planification.id = prise.planification_id
    JOIN medicament ON medicament.id = planification.medicament_id
    JOIN utilisateur ON utilisateur.id = medicament.utilisateur_id''';

  /// Prises prévues (ou reportées) dans [from, to[.
  Future<List<Intake>> intakes(
    DateTime from,
    DateTime to, {
    int? profileId,
  }) async {
    final a = from.millisecondsSinceEpoch, b = to.millisecondsSinceEpoch;
    final rows = await db.rawQuery(
      '$_intakeSelect WHERE ((date_heure_prevue >= ? AND date_heure_prevue < ?) '
      'OR (reporte_a >= ? AND reporte_a < ?)) '
      '${profileId == null ? '' : 'AND utilisateur.id = ? '}'
      'ORDER BY COALESCE(reporte_a, date_heure_prevue), medicament.nom',
      [a, b, a, b, ?profileId],
    );
    return rows.map(Intake.fromMap).toList();
  }

  Future<Intake?> intake(int id) async {
    final rows = await db.rawQuery('$_intakeSelect WHERE prise.id = ?', [id]);
    return rows.isEmpty ? null : Intake.fromMap(rows.first);
  }

  /// Change le statut d'une prise et ajuste le stock dans la même transaction.
  /// Valider deux fois la même prise ne décompte le stock qu'une fois.
  Future<StatusChange> setStatus(
    int intakeId,
    IntakeStatus status, {
    DateTime? postponedTo,
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    return db.transaction((tx) async {
      final rows = await tx.rawQuery(
        'SELECT prise.statut, prise.quantite_deduite, medicament.* FROM prise '
        'JOIN planification ON planification.id = prise.planification_id '
        'JOIN medicament ON medicament.id = planification.medicament_id '
        'WHERE prise.id = ?',
        [intakeId],
      );
      if (rows.isEmpty) return const StatusChange(changed: false);
      final row = rows.first;
      final old = IntakeStatus.values.byName(row['statut'] as String);
      if (old == status && status != IntakeStatus.postponed) {
        return const StatusChange(changed: false);
      }
      // Une prise déjà faite ne peut pas être reportée : il faut d'abord
      // l'annuler.
      if (old == IntakeStatus.taken && status == IntakeStatus.postponed) {
        return const StatusChange(changed: false);
      }

      var deducted = (row['quantite_deduite'] as num).toDouble();
      // Hors statut et quantité, les colonnes sont celles du médicament.
      final med = Medication.fromMap(row);
      var stock = med.stock;
      if (stock != null) {
        if (status == IntakeStatus.taken) {
          deducted = med.unitsPerDose < stock ? med.unitsPerDose : stock;
          stock -= deducted;
        } else if (old == IntakeStatus.taken) {
          stock += deducted;
          deducted = 0;
        }
        await tx.update(
          'medicament',
          {'stock': stock},
          where: 'id = ?',
          whereArgs: [med.id],
        );
      }

      await tx.update(
        'prise',
        {
          'statut': status.name,
          'date_heure_reelle': status == IntakeStatus.taken
              ? at.millisecondsSinceEpoch
              : null,
          'reporte_a': status == IntakeStatus.postponed
              ? postponedTo!.millisecondsSinceEpoch
              : null,
          'quantite_deduite': deducted,
        },
        where: 'id = ?',
        whereArgs: [intakeId],
      );

      final threshold = med.alertThreshold;
      final crossed =
          threshold != null &&
          med.stock != null &&
          med.stock! > threshold &&
          stock! <= threshold;
      return StatusChange(changed: true, lowStockReached: crossed ? med : null);
    });
  }

  // --- Rendez-vous ---

  Future<List<Appointment>> appointments({int? profileId}) async =>
      (await db.query(
        'rendez_vous',
        where: profileId == null ? null : 'utilisateur_id = ?',
        whereArgs: profileId == null ? null : [profileId],
        orderBy: 'date_heure',
      )).map(Appointment.fromMap).toList();

  Future<int> saveAppointment(Appointment a) =>
      _save('rendez_vous', a.id, a.toMap());

  Future<void> deleteAppointment(int id) =>
      db.delete('rendez_vous', where: 'id = ?', whereArgs: [id]);

  Future<int> _save(String table, int? id, Map<String, Object?> values) async {
    if (id == null) return db.insert(table, values);
    await db.update(table, values, where: 'id = ?', whereArgs: [id]);
    return id;
  }
}
