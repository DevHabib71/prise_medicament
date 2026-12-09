import 'dart:isolate';
import 'dart:ui';

import 'notification_service.dart';

/// Une prise validée depuis une notification rafraîchit l'écran.
void listenForChanges(void Function() onChange) {
  final port = ReceivePort();
  IsolateNameServer.removePortNameMapping(changePortName);
  IsolateNameServer.registerPortWithName(port.sendPort, changePortName);
  port.listen((_) => onChange());
}
