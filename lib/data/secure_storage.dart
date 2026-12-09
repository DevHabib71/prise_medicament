import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Lisible après le premier déverrouillage, pour que les actions des
/// notifications fonctionnent écran verrouillé (iOS).
const secureStorage = FlutterSecureStorage(
  iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
);
