import 'dart:convert';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'schema.dart';
import 'secure_storage.dart';

const _keyName = 'db_key';

/// Ouvre la base chiffrée (SQLCipher). La clé aléatoire est générée au premier
/// lancement et conservée dans le coffre du système.
Future<Database> openAppDatabase() async {
  var key = await secureStorage.read(key: _keyName);
  if (key == null) {
    final random = Random.secure();
    key = base64UrlEncode(List.generate(32, (_) => random.nextInt(256)));
    await secureStorage.write(key: _keyName, value: key);
  }
  return openDatabase(
    p.join(await getDatabasesPath(), 'medicaments.db'),
    password: key,
    version: schemaVersion,
    onConfigure: configureDatabase,
    onCreate: createSchema,
  );
}
