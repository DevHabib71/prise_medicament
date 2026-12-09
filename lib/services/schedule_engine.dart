import '../models/models.dart';

/// Instants de prise d'une planification dans l'intervalle [from, to].
///
/// Les calculs se font en heure « murale » : une prise de 8 h reste à 8 h
/// même après un changement d'heure.
List<DateTime> occurrences(Schedule s, DateTime from, DateTime to) {
  if (s.times.isEmpty) return [];
  final start = dayOf(s.startDate);
  final end = s.endDate == null
      ? null
      : DateTime(s.endDate!.year, s.endDate!.month, s.endDate!.day, 23, 59, 59);
  final upper = end != null && end.isBefore(to) ? end : to;
  final lower = from.isBefore(start) ? start : from;
  if (upper.isBefore(lower)) return [];

  final result = <DateTime>[];
  bool inRange(DateTime d) => !d.isBefore(lower) && !d.isAfter(upper);

  if (s.frequency == Frequency.everyXHours) {
    final step = s.intervalHours ?? 0;
    if (step <= 0) return [];
    final first = s.times.first;
    DateTime at(int k) => DateTime(
      start.year,
      start.month,
      start.day,
      first ~/ 60 + k * step,
      first % 60,
    );
    // On saute directement près de la borne basse.
    var k = (lower.difference(at(0)).inHours ~/ step) - 2;
    if (k < 0) k = 0;
    for (var d = at(k); !d.isAfter(upper); d = at(++k)) {
      if (inRange(d)) result.add(d);
    }
    return result;
  }

  final times = s.times.toSet().toList()..sort();
  for (
    var day = dayOf(lower);
    !day.isAfter(upper);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (s.frequency == Frequency.weekdays &&
        !s.weekdays.contains(day.weekday)) {
      continue;
    }
    for (final t in times) {
      final d = DateTime(day.year, day.month, day.day, t ~/ 60, t % 60);
      if (inRange(d)) result.add(d);
    }
  }
  return result;
}

/// Délai au-delà duquel une prise sans réponse compte comme manquée.
const missedAfter = Duration(hours: 1);

class Adherence {
  const Adherence(this.taken, this.due);

  final int taken;
  final int due;

  /// `null` quand aucune prise n'était attendue.
  int? get percent => due == 0 ? null : (taken * 100 / due).round();
}

/// Taux d'observance : prises effectuées / prises attendues.
Adherence adherenceOf(Iterable<Intake> intakes, DateTime now) {
  var taken = 0, due = 0;
  for (final i in intakes) {
    if (i.status == IntakeStatus.taken) {
      taken++;
      due++;
    } else if (i.status == IntakeStatus.skipped ||
        i.dueAt.add(missedAfter).isBefore(now)) {
      due++;
    }
  }
  return Adherence(taken, due);
}
