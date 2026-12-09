import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../ui/labels.dart';
import 'schedule_engine.dart';

/// Récapitulatif de l'historique à présenter au médecin.
Future<Uint8List> buildHistoryPdf({
  required AppLocalizations l10n,
  required Profile profile,
  required List<Intake> intakes,
  required DateTime from,
  required DateTime now,
}) async {
  final theme = pw.ThemeData.withFont(
    base: pw.Font.ttf(await rootBundle.load('assets/fonts/roboto-regular.ttf')),
    bold: pw.Font.ttf(await rootBundle.load('assets/fonts/roboto-bold.ttf')),
  );
  final date = DateFormat('dd/MM/yyyy', 'fr');
  final time = DateFormat.Hm('fr');

  // On n'imprime que les prises passées ou déjà renseignées.
  final done = intakes
      .where((i) => !i.isOpen || i.dueAt.isBefore(now))
      .toList();
  final byMed = <int, List<Intake>>{};
  for (final i in done) {
    byMed.putIfAbsent(i.medicationId, () => []).add(i);
  }

  String percent(Iterable<Intake> list) {
    final p = adherenceOf(list, now).percent;
    return p == null ? '-' : '$p %';
  }

  final doc = pw.Document(theme: theme);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      maxPages: 200,
      footer: (c) => pw.Text(
        '${l10n.disclaimer}   ${c.pageNumber}/${c.pagesCount}',
        style: const pw.TextStyle(fontSize: 8),
      ),
      build: (_) => [
        pw.Header(level: 0, text: l10n.pdfTitle),
        pw.Text(l10n.pdfPatient(profile.name, date.format(profile.birthDate))),
        pw.Text(l10n.pdfPeriod(date.format(from), date.format(now))),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          headers: [l10n.pdfMedication, l10n.adherence],
          data: [
            for (final list in byMed.values)
              [
                '${list.first.medicationName} ${list.first.dosage}',
                percent(list),
              ],
            [l10n.allMeds, percent(done)],
          ],
        ),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headers: [
            l10n.pdfDate,
            l10n.pdfTime,
            l10n.pdfMedication,
            l10n.pdfStatus,
          ],
          data: [
            for (final i in done)
              [
                date.format(i.scheduledAt),
                time.format(i.scheduledAt),
                '${i.medicationName} ${i.dosage}',
                statusLabel(l10n, i, now),
              ],
          ],
        ),
      ],
    ),
  );
  return doc.save();
}
