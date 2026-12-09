import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/repository.dart';
import 'l10n/app_localizations.dart';
import 'services/change_port_native.dart'
    if (dart.library.js_interop) 'services/change_port_web.dart';
import 'services/notification_service.dart';
import 'services/security_service.dart';
import 'services/settings.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final repo = Repository(await openAppDatabase());
    final settings = await Settings.load();
    final notifications = kIsWeb ? NoNotifications() : NotificationService();
    final security = SecurityService();
    final state = AppState(repo, notifications, settings, security);

    await notifications.init(
      onResponse: (response) async {
        await handleResponse(response, repo, notifications, settings);
        await state.reload();
      },
    );

    listenForChanges(state.reload);

    await state.reload();
    runApp(
      ChangeNotifierProvider.value(
        value: state,
        child: MedicationApp(locked: await security.hasPin()),
      ),
    );
  } catch (error, stack) {
    debugPrint('Démarrage impossible : $error\n$stack');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                lookupAppLocalizations(const Locale('fr')).startupError,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
