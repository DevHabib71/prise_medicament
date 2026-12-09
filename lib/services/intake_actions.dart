import '../data/repository.dart';
import '../models/models.dart';
import 'notification_service.dart';
import 'settings.dart';

/// Validation d'une prise depuis une notification.
Future<void> applyStatus(
  Repository repo,
  NotificationService notifications,
  Settings settings,
  int intakeId,
  IntakeStatus status, {
  DateTime? postponedTo,
}) async {
  final change = await repo.setStatus(
    intakeId,
    status,
    postponedTo: postponedTo,
  );
  await updateReminders(repo, notifications, settings, intakeId, change);
}

/// Ajuste les rappels après un changement de statut.
Future<void> updateReminders(
  Repository repo,
  NotificationService notifications,
  Settings settings,
  int intakeId,
  StatusChange change,
) async {
  await notifications.cancelIntake(intakeId);
  final intake = await repo.intake(intakeId);
  if (intake != null && intake.isOpen) {
    // Reportée, ou saisie annulée : le rappel revient s'il est à venir.
    await notifications.scheduleIntake(intake, settings);
  }
  if (change.lowStockReached != null) {
    await notifications.showLowStock(change.lowStockReached!, settings);
  }
}
