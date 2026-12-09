import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/schedule_engine.dart';

String mealLabel(AppLocalizations l, MealRule rule) => switch (rule) {
  MealRule.none => l.mealNone,
  MealRule.before => l.mealBefore,
  MealRule.during => l.mealDuring,
  MealRule.after => l.mealAfter,
};

String formLabel(AppLocalizations l, MedForm form) => switch (form) {
  MedForm.tablet => l.formTablet,
  MedForm.capsule => l.formCapsule,
  MedForm.syrup => l.formSyrup,
  MedForm.injection => l.formInjection,
  MedForm.drops => l.formDrops,
  MedForm.inhaler => l.formInhaler,
  MedForm.ointment => l.formOintment,
  MedForm.other => l.formOther,
};

String statusLabel(AppLocalizations l, Intake i, DateTime now) =>
    switch (i.status) {
      IntakeStatus.taken => l.taken,
      IntakeStatus.skipped => l.skipped,
      _ when i.dueAt.add(missedAfter).isBefore(now) => l.missed,
      IntakeStatus.postponed => l.postponed,
      IntakeStatus.pending => l.pending,
    };

/// 2.0 -> « 2 », 2.5 -> « 2,5 ».
String quantity(double v) => v == v.roundToDouble()
    ? v.round().toString()
    : v.toString().replaceAll('.', ',');
