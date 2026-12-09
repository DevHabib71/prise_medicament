import 'dart:typed_data';

enum MedForm {
  tablet,
  capsule,
  syrup,
  injection,
  drops,
  inhaler,
  ointment,
  other,
}

enum Frequency { daily, weekdays, everyXHours }

enum MealRule { none, before, during, after }

enum IntakeStatus { pending, taken, skipped, postponed }

String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

int _ms(DateTime d) => d.millisecondsSinceEpoch;
DateTime _date(Object ms) => DateTime.fromMillisecondsSinceEpoch(ms as int);

/// Utilisateur (profil).
class Profile {
  Profile({this.id, required this.name, required this.birthDate});

  final int? id;
  final String name;
  final DateTime birthDate;

  Map<String, Object?> toMap() => {
    'id': id,
    'nom': name,
    'date_naissance': isoDay(birthDate),
  };

  factory Profile.fromMap(Map<String, Object?> m) => Profile(
    id: m['id'] as int,
    name: m['nom'] as String,
    birthDate: DateTime.parse(m['date_naissance'] as String),
  );
}

class Medication {
  Medication({
    this.id,
    required this.profileId,
    required this.name,
    this.dosage = '',
    this.form = MedForm.tablet,
    this.photo,
    this.stock,
    this.alertThreshold,
    this.unitsPerDose = 1,
  });

  final int? id;
  final int profileId;
  final String name;
  final String dosage;
  final MedForm form;

  /// Photo de la boîte, stockée dans la base pour être chiffrée avec le reste.
  final Uint8List? photo;

  /// `null` : le stock n'est pas suivi.
  final double? stock;
  final double? alertThreshold;
  final double unitsPerDose;

  bool get lowStock =>
      stock != null && alertThreshold != null && stock! <= alertThreshold!;

  Map<String, Object?> toMap() => {
    'id': id,
    'utilisateur_id': profileId,
    'nom': name,
    'dosage': dosage,
    'forme': form.name,
    'photo': photo,
    'stock': stock,
    'seuil_alerte': alertThreshold,
    'unites_par_prise': unitsPerDose,
  };

  factory Medication.fromMap(Map<String, Object?> m) => Medication(
    id: m['id'] as int,
    profileId: m['utilisateur_id'] as int,
    name: m['nom'] as String,
    dosage: m['dosage'] as String,
    form: MedForm.values.byName(m['forme'] as String),
    photo: m['photo'] as Uint8List?,
    stock: (m['stock'] as num?)?.toDouble(),
    alertThreshold: (m['seuil_alerte'] as num?)?.toDouble(),
    unitsPerDose: (m['unites_par_prise'] as num).toDouble(),
  );
}

/// Planification.
class Schedule {
  Schedule({
    this.id,
    required this.medicationId,
    required this.frequency,
    required this.times,
    this.weekdays = const {},
    this.intervalHours,
    required this.startDate,
    this.endDate,
    this.mealRule = MealRule.none,
    required this.validFrom,
    this.generatedUntil,
  });

  final int? id;
  final int medicationId;
  final Frequency frequency;

  /// Heures de prise en minutes depuis minuit. Pour [Frequency.everyXHours],
  /// seule la première compte : c'est l'heure de la première prise.
  final List<int> times;

  /// 1 = lundi ... 7 = dimanche.
  final Set<int> weekdays;
  final int? intervalHours;
  final DateTime startDate;

  /// Dernier jour inclus.
  final DateTime? endDate;
  final MealRule mealRule;

  /// Aucune prise n'est créée avant cet instant (création ou modification).
  final DateTime validFrom;
  final DateTime? generatedUntil;

  /// Vrai si les deux planifications produisent les mêmes prises.
  bool sameTiming(Schedule o) =>
      frequency == o.frequency &&
      times.join(',') == o.times.join(',') &&
      (weekdays.toList()..sort()).join(',') ==
          (o.weekdays.toList()..sort()).join(',') &&
      intervalHours == o.intervalHours &&
      isoDay(startDate) == isoDay(o.startDate) &&
      (endDate == null ? null : isoDay(endDate!)) ==
          (o.endDate == null ? null : isoDay(o.endDate!));

  Map<String, Object?> toMap() => {
    'id': id,
    'medicament_id': medicationId,
    'frequence': frequency.name,
    'heures': times.join(','),
    'jours': weekdays.join(','),
    'intervalle_heures': intervalHours,
    'date_debut': isoDay(startDate),
    'date_fin': endDate == null ? null : isoDay(endDate!),
    'consigne_repas': mealRule.name,
    'valide_depuis': _ms(validFrom),
    'genere_jusqua': generatedUntil == null ? null : _ms(generatedUntil!),
  };

  static List<int> _ints(String s) =>
      s.isEmpty ? [] : s.split(',').map(int.parse).toList();

  factory Schedule.fromMap(Map<String, Object?> m) => Schedule(
    id: m['id'] as int,
    medicationId: m['medicament_id'] as int,
    frequency: Frequency.values.byName(m['frequence'] as String),
    times: _ints(m['heures'] as String),
    weekdays: _ints(m['jours'] as String).toSet(),
    intervalHours: m['intervalle_heures'] as int?,
    startDate: DateTime.parse(m['date_debut'] as String),
    endDate: m['date_fin'] == null
        ? null
        : DateTime.parse(m['date_fin'] as String),
    mealRule: MealRule.values.byName(m['consigne_repas'] as String),
    validFrom: _date(m['valide_depuis']!),
    generatedUntil: m['genere_jusqua'] == null
        ? null
        : _date(m['genere_jusqua']!),
  );
}

/// Prise, enrichie des informations du médicament pour l'affichage.
class Intake {
  Intake({
    required this.id,
    required this.scheduleId,
    required this.scheduledAt,
    required this.status,
    this.actualAt,
    this.postponedTo,
    required this.medicationId,
    required this.medicationName,
    required this.dosage,
    required this.profileId,
    required this.profileName,
    required this.mealRule,
  });

  final int id;
  final int scheduleId;
  final DateTime scheduledAt;
  final IntakeStatus status;
  final DateTime? actualAt;
  final DateTime? postponedTo;
  final int medicationId;
  final String medicationName;
  final String dosage;
  final int profileId;
  final String profileName;
  final MealRule mealRule;

  /// Heure à laquelle la prise est attendue, report compris.
  DateTime get dueAt => postponedTo ?? scheduledAt;

  bool get isOpen =>
      status == IntakeStatus.pending || status == IntakeStatus.postponed;

  bool isLate(DateTime now) => isOpen && dueAt.isBefore(now);

  factory Intake.fromMap(Map<String, Object?> m) => Intake(
    id: m['id'] as int,
    scheduleId: m['planification_id'] as int,
    scheduledAt: _date(m['date_heure_prevue']!),
    status: IntakeStatus.values.byName(m['statut'] as String),
    actualAt: m['date_heure_reelle'] == null
        ? null
        : _date(m['date_heure_reelle']!),
    postponedTo: m['reporte_a'] == null ? null : _date(m['reporte_a']!),
    medicationId: m['medicament_id'] as int,
    medicationName: m['medicament_nom'] as String,
    dosage: m['dosage'] as String,
    profileId: m['utilisateur_id'] as int,
    profileName: m['utilisateur_nom'] as String,
    mealRule: MealRule.values.byName(m['consigne_repas'] as String),
  );
}

/// RendezVous.
class Appointment {
  Appointment({
    this.id,
    required this.profileId,
    required this.doctor,
    required this.dateTime,
    this.place = '',
    this.note = '',
  });

  final int? id;
  final int profileId;
  final String doctor;
  final DateTime dateTime;
  final String place;
  final String note;

  Map<String, Object?> toMap() => {
    'id': id,
    'utilisateur_id': profileId,
    'medecin': doctor,
    'date_heure': _ms(dateTime),
    'lieu': place,
    'note': note,
  };

  factory Appointment.fromMap(Map<String, Object?> m) => Appointment(
    id: m['id'] as int,
    profileId: m['utilisateur_id'] as int,
    doctor: m['medecin'] as String,
    dateTime: _date(m['date_heure']!),
    place: m['lieu'] as String,
    note: m['note'] as String,
  );
}
