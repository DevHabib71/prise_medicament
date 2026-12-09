// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mes médicaments';

  @override
  String get welcomeTitle => 'Bienvenue';

  @override
  String get welcomeText =>
      'Enregistrez vos médicaments, recevez des rappels à l\'heure prévue et suivez vos prises. Tout reste sur votre téléphone, sans Internet.';

  @override
  String get disclaimerTitle => 'Avertissement médical';

  @override
  String get disclaimer =>
      'Cette application est un outil d\'organisation. Elle ne remplace pas l\'avis d\'un médecin ou d\'un pharmacien. Ne modifiez jamais un traitement sans leur accord.';

  @override
  String get accept => 'J\'ai compris';

  @override
  String get firstProfile => 'Qui prend le traitement ?';

  @override
  String get start => 'Commencer';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get add => 'Ajouter';

  @override
  String get ok => 'OK';

  @override
  String get required => 'Champ obligatoire';

  @override
  String get invalidNumber => 'Nombre invalide';

  @override
  String get tabToday => 'Aujourd\'hui';

  @override
  String get tabMeds => 'Médicaments';

  @override
  String get tabHistory => 'Historique';

  @override
  String get tabStock => 'Stock';

  @override
  String get settings => 'Paramètres';

  @override
  String get appointments => 'Rendez-vous';

  @override
  String get profiles => 'Profils';

  @override
  String get addProfile => 'Ajouter un profil';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get name => 'Nom';

  @override
  String get birthDate => 'Date de naissance';

  @override
  String get chooseDate => 'Choisir une date';

  @override
  String deleteProfileConfirm(String name) {
    return 'Supprimer le profil « $name », ses médicaments, son historique et ses rendez-vous ?';
  }

  @override
  String get lastProfile => 'Il faut garder au moins un profil.';

  @override
  String get late => 'En retard';

  @override
  String get next => 'Prochaine prise';

  @override
  String get todayIntakes => 'Prises du jour';

  @override
  String get noIntakes => 'Aucune prise prévue aujourd\'hui.';

  @override
  String get taken => 'Prise';

  @override
  String get skipped => 'Ignorée';

  @override
  String get postponed => 'Reportée';

  @override
  String get pending => 'À prendre';

  @override
  String get missed => 'Manquée';

  @override
  String get markTaken => 'Prendre';

  @override
  String get skip => 'Ignorer';

  @override
  String get postpone => 'Reporter';

  @override
  String get undo => 'Annuler la saisie';

  @override
  String get postponeBy => 'Reporter de combien ?';

  @override
  String minutes(int n) {
    return '$n minutes';
  }

  @override
  String takenAt(String time) {
    return 'Prise à $time';
  }

  @override
  String postponedUntil(String time) {
    return 'Reportée à $time';
  }

  @override
  String get earlyTitle => 'Prise en avance';

  @override
  String earlyText(String time) {
    return 'Cette prise est prévue le $time. La marquer comme prise maintenant ?';
  }

  @override
  String get notifDisabled =>
      'Les rappels ne peuvent pas sonner à l\'heure : autorisez les notifications et les alarmes.';

  @override
  String get allow => 'Autoriser';

  @override
  String get noMeds => 'Aucun médicament. Appuyez sur « Ajouter ».';

  @override
  String get addMed => 'Ajouter un médicament';

  @override
  String get editMed => 'Modifier le médicament';

  @override
  String get medName => 'Nom du médicament';

  @override
  String get dosage => 'Dosage (ex. 500 mg)';

  @override
  String get form => 'Forme';

  @override
  String get formTablet => 'Comprimé';

  @override
  String get formCapsule => 'Gélule';

  @override
  String get formSyrup => 'Sirop';

  @override
  String get formInjection => 'Injection';

  @override
  String get formDrops => 'Gouttes';

  @override
  String get formInhaler => 'Inhalateur';

  @override
  String get formOintment => 'Pommade';

  @override
  String get formOther => 'Autre';

  @override
  String get photo => 'Photo de la boîte';

  @override
  String get camera => 'Appareil photo';

  @override
  String get gallery => 'Galerie';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get scheduled => 'Prises programmées';

  @override
  String get frequency => 'Fréquence';

  @override
  String get daily => 'Tous les jours';

  @override
  String get weekdays => 'Certains jours';

  @override
  String get everyX => 'Toutes les X heures';

  @override
  String get intervalHours => 'Intervalle en heures';

  @override
  String get times => 'Heures de prise';

  @override
  String get firstTime => 'Heure de la première prise';

  @override
  String get addTime => 'Ajouter une heure';

  @override
  String get chooseDays => 'Choisissez au moins un jour.';

  @override
  String get chooseTimes => 'Ajoutez au moins une heure.';

  @override
  String get startDate => 'Date de début';

  @override
  String get endDate => 'Date de fin';

  @override
  String get noEnd => 'Sans date de fin';

  @override
  String get endBeforeStart => 'La date de fin précède la date de début.';

  @override
  String get mealRule => 'Consigne';

  @override
  String get mealNone => 'Indifférent';

  @override
  String get mealBefore => 'Avant le repas';

  @override
  String get mealDuring => 'Pendant le repas';

  @override
  String get mealAfter => 'Après le repas';

  @override
  String get trackStock => 'Suivre le stock';

  @override
  String get stockLeft => 'Unités restantes';

  @override
  String get threshold => 'Seuil d\'alerte';

  @override
  String get unitsPerDose => 'Unités par prise';

  @override
  String deleteMedConfirm(String name) {
    return 'Supprimer « $name » et tout son historique ?';
  }

  @override
  String get noStock =>
      'Aucun stock suivi. Activez « Suivre le stock » sur un médicament.';

  @override
  String units(String n) {
    return '$n unité(s)';
  }

  @override
  String get toRenew => 'À renouveler';

  @override
  String get restock => 'Ajouter au stock';

  @override
  String get quantityAdded => 'Quantité ajoutée';

  @override
  String get adherence => 'Observance';

  @override
  String get allMeds => 'Tous les médicaments';

  @override
  String lastDays(int n) {
    return '$n jours';
  }

  @override
  String takenOutOf(int taken, int due) {
    return '$taken prise(s) sur $due attendue(s)';
  }

  @override
  String get noData => 'Pas encore de données';

  @override
  String get noIntakeThatDay => 'Aucune prise ce jour-là.';

  @override
  String get legendAll => 'Tout pris';

  @override
  String get legendPartial => 'En partie';

  @override
  String get legendNone => 'Rien pris';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get exportPdf => 'Exporter en PDF';

  @override
  String get pdfTitle => 'Suivi des prises de médicaments';

  @override
  String pdfPatient(String name, String birth) {
    return 'Patient : $name (né(e) le $birth)';
  }

  @override
  String pdfPeriod(String from, String to) {
    return 'Période : du $from au $to';
  }

  @override
  String get pdfMedication => 'Médicament';

  @override
  String get pdfDate => 'Date';

  @override
  String get pdfTime => 'Heure prévue';

  @override
  String get pdfStatus => 'Statut';

  @override
  String get noAppointments => 'Aucun rendez-vous.';

  @override
  String get addAppointment => 'Ajouter un rendez-vous';

  @override
  String get editAppointment => 'Modifier le rendez-vous';

  @override
  String get doctor => 'Médecin';

  @override
  String get dateTime => 'Date et heure';

  @override
  String get place => 'Lieu';

  @override
  String get note => 'Note';

  @override
  String get security => 'Sécurité';

  @override
  String get pinLock => 'Protéger par un code PIN';

  @override
  String get biometrics => 'Déverrouiller avec l\'empreinte ou le visage';

  @override
  String get changePin => 'Changer le code PIN';

  @override
  String get enterPin => 'Saisissez votre code PIN';

  @override
  String get newPin => 'Choisissez un code à 4 chiffres';

  @override
  String get confirmPin => 'Confirmez le code';

  @override
  String get pinMismatch => 'Les codes sont différents. Recommencez.';

  @override
  String get wrongPin => 'Code incorrect';

  @override
  String tooManyAttempts(int n) {
    return 'Trop d\'essais. Patientez $n secondes.';
  }

  @override
  String get pinWarning =>
      'Un code PIN oublié ne peut pas être récupéré. Sans empreinte activée, il faudrait réinstaller l\'application et vos données seraient perdues.';

  @override
  String get unlockReason => 'Déverrouiller vos données de santé';

  @override
  String get useBiometrics => 'Utiliser l\'empreinte';

  @override
  String get display => 'Affichage';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get notifications => 'Notifications';

  @override
  String get sound => 'Son';

  @override
  String get vibration => 'Vibration';

  @override
  String get hideNames => 'Masquer le nom des médicaments';

  @override
  String get testNotification => 'Tester une notification';

  @override
  String get testBody => 'Les notifications fonctionnent.';

  @override
  String get reminderTitle => 'Rappel de prise';

  @override
  String get reminderGeneric => 'Ouvrez l\'application pour voir le détail.';

  @override
  String get reminderAgain => 'Rappel : prise non confirmée';

  @override
  String get actionTaken => 'Prise';

  @override
  String get actionPostpone => 'Reporter 15 min';

  @override
  String get actionSkip => 'Ignorer';

  @override
  String get channelName => 'Rappels de prise';

  @override
  String get stockAlertTitle => 'Stock bientôt épuisé';

  @override
  String stockAlertBody(String name) {
    return 'Pensez à renouveler : $name';
  }

  @override
  String get appointmentTitle => 'Rendez-vous demain';

  @override
  String appointmentBody(String doctor, String time) {
    return '$doctor à $time';
  }

  @override
  String get refillWindowTitle => 'Ouvrez l\'application';

  @override
  String get refillWindowBody =>
      'Ouvrez-la pour continuer à recevoir vos rappels.';

  @override
  String get webDemo =>
      'Version navigateur pour essai : aucun rappel ne sonne et les données ne sont pas chiffrées. N\'y saisissez pas de vraies données de santé.';

  @override
  String get about => 'À propos';

  @override
  String get startupError =>
      'Impossible d\'ouvrir les données. Fermez l\'application et réessayez.';
}
