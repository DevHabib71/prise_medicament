import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes médicaments'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcomeTitle;

  /// No description provided for @welcomeText.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrez vos médicaments, recevez des rappels à l\'heure prévue et suivez vos prises. Tout reste sur votre téléphone, sans Internet.'**
  String get welcomeText;

  /// No description provided for @disclaimerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avertissement médical'**
  String get disclaimerTitle;

  /// No description provided for @disclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Cette application est un outil d\'organisation. Elle ne remplace pas l\'avis d\'un médecin ou d\'un pharmacien. Ne modifiez jamais un traitement sans leur accord.'**
  String get disclaimer;

  /// No description provided for @accept.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai compris'**
  String get accept;

  /// No description provided for @firstProfile.
  ///
  /// In fr, this message translates to:
  /// **'Qui prend le traitement ?'**
  String get firstProfile;

  /// No description provided for @start.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get start;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @required.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get required;

  /// No description provided for @invalidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get invalidNumber;

  /// No description provided for @tabToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get tabToday;

  /// No description provided for @tabMeds.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments'**
  String get tabMeds;

  /// No description provided for @tabHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get tabHistory;

  /// No description provided for @tabStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get tabStock;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @appointments.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get appointments;

  /// No description provided for @profiles.
  ///
  /// In fr, this message translates to:
  /// **'Profils'**
  String get profiles;

  /// No description provided for @addProfile.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un profil'**
  String get addProfile;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfile;

  /// No description provided for @name.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get name;

  /// No description provided for @birthDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get birthDate;

  /// No description provided for @chooseDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get chooseDate;

  /// No description provided for @deleteProfileConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le profil « {name} », ses médicaments, son historique et ses rendez-vous ?'**
  String deleteProfileConfirm(String name);

  /// No description provided for @lastProfile.
  ///
  /// In fr, this message translates to:
  /// **'Il faut garder au moins un profil.'**
  String get lastProfile;

  /// No description provided for @late.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get late;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine prise'**
  String get next;

  /// No description provided for @todayIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Prises du jour'**
  String get todayIntakes;

  /// No description provided for @noIntakes.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise prévue aujourd\'hui.'**
  String get noIntakes;

  /// No description provided for @taken.
  ///
  /// In fr, this message translates to:
  /// **'Prise'**
  String get taken;

  /// No description provided for @skipped.
  ///
  /// In fr, this message translates to:
  /// **'Ignorée'**
  String get skipped;

  /// No description provided for @postponed.
  ///
  /// In fr, this message translates to:
  /// **'Reportée'**
  String get postponed;

  /// No description provided for @pending.
  ///
  /// In fr, this message translates to:
  /// **'À prendre'**
  String get pending;

  /// No description provided for @missed.
  ///
  /// In fr, this message translates to:
  /// **'Manquée'**
  String get missed;

  /// No description provided for @markTaken.
  ///
  /// In fr, this message translates to:
  /// **'Prendre'**
  String get markTaken;

  /// No description provided for @skip.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get skip;

  /// No description provided for @postpone.
  ///
  /// In fr, this message translates to:
  /// **'Reporter'**
  String get postpone;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la saisie'**
  String get undo;

  /// No description provided for @postponeBy.
  ///
  /// In fr, this message translates to:
  /// **'Reporter de combien ?'**
  String get postponeBy;

  /// No description provided for @minutes.
  ///
  /// In fr, this message translates to:
  /// **'{n} minutes'**
  String minutes(int n);

  /// No description provided for @takenAt.
  ///
  /// In fr, this message translates to:
  /// **'Prise à {time}'**
  String takenAt(String time);

  /// No description provided for @postponedUntil.
  ///
  /// In fr, this message translates to:
  /// **'Reportée à {time}'**
  String postponedUntil(String time);

  /// No description provided for @earlyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prise en avance'**
  String get earlyTitle;

  /// No description provided for @earlyText.
  ///
  /// In fr, this message translates to:
  /// **'Cette prise est prévue le {time}. La marquer comme prise maintenant ?'**
  String earlyText(String time);

  /// No description provided for @notifDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Les rappels ne peuvent pas sonner à l\'heure : autorisez les notifications et les alarmes.'**
  String get notifDisabled;

  /// No description provided for @allow.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get allow;

  /// No description provided for @noMeds.
  ///
  /// In fr, this message translates to:
  /// **'Aucun médicament. Appuyez sur « Ajouter ».'**
  String get noMeds;

  /// No description provided for @addMed.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un médicament'**
  String get addMed;

  /// No description provided for @editMed.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le médicament'**
  String get editMed;

  /// No description provided for @medName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du médicament'**
  String get medName;

  /// No description provided for @dosage.
  ///
  /// In fr, this message translates to:
  /// **'Dosage (ex. 500 mg)'**
  String get dosage;

  /// No description provided for @form.
  ///
  /// In fr, this message translates to:
  /// **'Forme'**
  String get form;

  /// No description provided for @formTablet.
  ///
  /// In fr, this message translates to:
  /// **'Comprimé'**
  String get formTablet;

  /// No description provided for @formCapsule.
  ///
  /// In fr, this message translates to:
  /// **'Gélule'**
  String get formCapsule;

  /// No description provided for @formSyrup.
  ///
  /// In fr, this message translates to:
  /// **'Sirop'**
  String get formSyrup;

  /// No description provided for @formInjection.
  ///
  /// In fr, this message translates to:
  /// **'Injection'**
  String get formInjection;

  /// No description provided for @formDrops.
  ///
  /// In fr, this message translates to:
  /// **'Gouttes'**
  String get formDrops;

  /// No description provided for @formInhaler.
  ///
  /// In fr, this message translates to:
  /// **'Inhalateur'**
  String get formInhaler;

  /// No description provided for @formOintment.
  ///
  /// In fr, this message translates to:
  /// **'Pommade'**
  String get formOintment;

  /// No description provided for @formOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get formOther;

  /// No description provided for @photo.
  ///
  /// In fr, this message translates to:
  /// **'Photo de la boîte'**
  String get photo;

  /// No description provided for @camera.
  ///
  /// In fr, this message translates to:
  /// **'Appareil photo'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In fr, this message translates to:
  /// **'Galerie'**
  String get gallery;

  /// No description provided for @removePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get removePhoto;

  /// No description provided for @scheduled.
  ///
  /// In fr, this message translates to:
  /// **'Prises programmées'**
  String get scheduled;

  /// No description provided for @frequency.
  ///
  /// In fr, this message translates to:
  /// **'Fréquence'**
  String get frequency;

  /// No description provided for @daily.
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours'**
  String get daily;

  /// No description provided for @weekdays.
  ///
  /// In fr, this message translates to:
  /// **'Certains jours'**
  String get weekdays;

  /// No description provided for @everyX.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les X heures'**
  String get everyX;

  /// No description provided for @intervalHours.
  ///
  /// In fr, this message translates to:
  /// **'Intervalle en heures'**
  String get intervalHours;

  /// No description provided for @times.
  ///
  /// In fr, this message translates to:
  /// **'Heures de prise'**
  String get times;

  /// No description provided for @firstTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure de la première prise'**
  String get firstTime;

  /// No description provided for @addTime.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une heure'**
  String get addTime;

  /// No description provided for @chooseDays.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un jour.'**
  String get chooseDays;

  /// No description provided for @chooseTimes.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins une heure.'**
  String get chooseTimes;

  /// No description provided for @startDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de début'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de fin'**
  String get endDate;

  /// No description provided for @noEnd.
  ///
  /// In fr, this message translates to:
  /// **'Sans date de fin'**
  String get noEnd;

  /// No description provided for @endBeforeStart.
  ///
  /// In fr, this message translates to:
  /// **'La date de fin précède la date de début.'**
  String get endBeforeStart;

  /// No description provided for @mealRule.
  ///
  /// In fr, this message translates to:
  /// **'Consigne'**
  String get mealRule;

  /// No description provided for @mealNone.
  ///
  /// In fr, this message translates to:
  /// **'Indifférent'**
  String get mealNone;

  /// No description provided for @mealBefore.
  ///
  /// In fr, this message translates to:
  /// **'Avant le repas'**
  String get mealBefore;

  /// No description provided for @mealDuring.
  ///
  /// In fr, this message translates to:
  /// **'Pendant le repas'**
  String get mealDuring;

  /// No description provided for @mealAfter.
  ///
  /// In fr, this message translates to:
  /// **'Après le repas'**
  String get mealAfter;

  /// No description provided for @trackStock.
  ///
  /// In fr, this message translates to:
  /// **'Suivre le stock'**
  String get trackStock;

  /// No description provided for @stockLeft.
  ///
  /// In fr, this message translates to:
  /// **'Unités restantes'**
  String get stockLeft;

  /// No description provided for @threshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte'**
  String get threshold;

  /// No description provided for @unitsPerDose.
  ///
  /// In fr, this message translates to:
  /// **'Unités par prise'**
  String get unitsPerDose;

  /// No description provided for @deleteMedConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » et tout son historique ?'**
  String deleteMedConfirm(String name);

  /// No description provided for @noStock.
  ///
  /// In fr, this message translates to:
  /// **'Aucun stock suivi. Activez « Suivre le stock » sur un médicament.'**
  String get noStock;

  /// No description provided for @units.
  ///
  /// In fr, this message translates to:
  /// **'{n} unité(s)'**
  String units(String n);

  /// No description provided for @toRenew.
  ///
  /// In fr, this message translates to:
  /// **'À renouveler'**
  String get toRenew;

  /// No description provided for @restock.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au stock'**
  String get restock;

  /// No description provided for @quantityAdded.
  ///
  /// In fr, this message translates to:
  /// **'Quantité ajoutée'**
  String get quantityAdded;

  /// No description provided for @adherence.
  ///
  /// In fr, this message translates to:
  /// **'Observance'**
  String get adherence;

  /// No description provided for @allMeds.
  ///
  /// In fr, this message translates to:
  /// **'Tous les médicaments'**
  String get allMeds;

  /// No description provided for @lastDays.
  ///
  /// In fr, this message translates to:
  /// **'{n} jours'**
  String lastDays(int n);

  /// No description provided for @takenOutOf.
  ///
  /// In fr, this message translates to:
  /// **'{taken} prise(s) sur {due} attendue(s)'**
  String takenOutOf(int taken, int due);

  /// No description provided for @noData.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de données'**
  String get noData;

  /// No description provided for @noIntakeThatDay.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise ce jour-là.'**
  String get noIntakeThatDay;

  /// No description provided for @legendAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout pris'**
  String get legendAll;

  /// No description provided for @legendPartial.
  ///
  /// In fr, this message translates to:
  /// **'En partie'**
  String get legendPartial;

  /// No description provided for @legendNone.
  ///
  /// In fr, this message translates to:
  /// **'Rien pris'**
  String get legendNone;

  /// No description provided for @previousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get nextMonth;

  /// No description provided for @exportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en PDF'**
  String get exportPdf;

  /// No description provided for @pdfTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi des prises de médicaments'**
  String get pdfTitle;

  /// No description provided for @pdfPatient.
  ///
  /// In fr, this message translates to:
  /// **'Patient : {name} (né(e) le {birth})'**
  String pdfPatient(String name, String birth);

  /// No description provided for @pdfPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Période : du {from} au {to}'**
  String pdfPeriod(String from, String to);

  /// No description provided for @pdfMedication.
  ///
  /// In fr, this message translates to:
  /// **'Médicament'**
  String get pdfMedication;

  /// No description provided for @pdfDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get pdfDate;

  /// No description provided for @pdfTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure prévue'**
  String get pdfTime;

  /// No description provided for @pdfStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get pdfStatus;

  /// No description provided for @noAppointments.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rendez-vous.'**
  String get noAppointments;

  /// No description provided for @addAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un rendez-vous'**
  String get addAppointment;

  /// No description provided for @editAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le rendez-vous'**
  String get editAppointment;

  /// No description provided for @doctor.
  ///
  /// In fr, this message translates to:
  /// **'Médecin'**
  String get doctor;

  /// No description provided for @dateTime.
  ///
  /// In fr, this message translates to:
  /// **'Date et heure'**
  String get dateTime;

  /// No description provided for @place.
  ///
  /// In fr, this message translates to:
  /// **'Lieu'**
  String get place;

  /// No description provided for @note.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @security.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité'**
  String get security;

  /// No description provided for @pinLock.
  ///
  /// In fr, this message translates to:
  /// **'Protéger par un code PIN'**
  String get pinLock;

  /// No description provided for @biometrics.
  ///
  /// In fr, this message translates to:
  /// **'Déverrouiller avec l\'empreinte ou le visage'**
  String get biometrics;

  /// No description provided for @changePin.
  ///
  /// In fr, this message translates to:
  /// **'Changer le code PIN'**
  String get changePin;

  /// No description provided for @enterPin.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre code PIN'**
  String get enterPin;

  /// No description provided for @newPin.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un code à 4 chiffres'**
  String get newPin;

  /// No description provided for @confirmPin.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez le code'**
  String get confirmPin;

  /// No description provided for @pinMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les codes sont différents. Recommencez.'**
  String get pinMismatch;

  /// No description provided for @wrongPin.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect'**
  String get wrongPin;

  /// No description provided for @tooManyAttempts.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais. Patientez {n} secondes.'**
  String tooManyAttempts(int n);

  /// No description provided for @pinWarning.
  ///
  /// In fr, this message translates to:
  /// **'Un code PIN oublié ne peut pas être récupéré. Sans empreinte activée, il faudrait réinstaller l\'application et vos données seraient perdues.'**
  String get pinWarning;

  /// No description provided for @unlockReason.
  ///
  /// In fr, this message translates to:
  /// **'Déverrouiller vos données de santé'**
  String get unlockReason;

  /// No description provided for @useBiometrics.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser l\'empreinte'**
  String get useBiometrics;

  /// No description provided for @display.
  ///
  /// In fr, this message translates to:
  /// **'Affichage'**
  String get display;

  /// No description provided for @textSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get textSize;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @sound.
  ///
  /// In fr, this message translates to:
  /// **'Son'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In fr, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @hideNames.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le nom des médicaments'**
  String get hideNames;

  /// No description provided for @testNotification.
  ///
  /// In fr, this message translates to:
  /// **'Tester une notification'**
  String get testNotification;

  /// No description provided for @testBody.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications fonctionnent.'**
  String get testBody;

  /// No description provided for @reminderTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rappel de prise'**
  String get reminderTitle;

  /// No description provided for @reminderGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez l\'application pour voir le détail.'**
  String get reminderGeneric;

  /// No description provided for @reminderAgain.
  ///
  /// In fr, this message translates to:
  /// **'Rappel : prise non confirmée'**
  String get reminderAgain;

  /// No description provided for @actionTaken.
  ///
  /// In fr, this message translates to:
  /// **'Prise'**
  String get actionTaken;

  /// No description provided for @actionPostpone.
  ///
  /// In fr, this message translates to:
  /// **'Reporter 15 min'**
  String get actionPostpone;

  /// No description provided for @actionSkip.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get actionSkip;

  /// No description provided for @channelName.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de prise'**
  String get channelName;

  /// No description provided for @stockAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Stock bientôt épuisé'**
  String get stockAlertTitle;

  /// No description provided for @stockAlertBody.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à renouveler : {name}'**
  String stockAlertBody(String name);

  /// No description provided for @appointmentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous demain'**
  String get appointmentTitle;

  /// No description provided for @appointmentBody.
  ///
  /// In fr, this message translates to:
  /// **'{doctor} à {time}'**
  String appointmentBody(String doctor, String time);

  /// No description provided for @refillWindowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez l\'application'**
  String get refillWindowTitle;

  /// No description provided for @refillWindowBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez-la pour continuer à recevoir vos rappels.'**
  String get refillWindowBody;

  /// No description provided for @webDemo.
  ///
  /// In fr, this message translates to:
  /// **'Version navigateur pour essai : aucun rappel ne sonne et les données ne sont pas chiffrées. N\'y saisissez pas de vraies données de santé.'**
  String get webDemo;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @startupError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir les données. Fermez l\'application et réessayez.'**
  String get startupError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
