import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'schema.dart';

/// Navigateur : version de démonstration, base **non chiffrée** (SQLCipher
/// n'existe pas sur le web).
Future<Database> openAppDatabase() => databaseFactoryFfiWeb.openDatabase(
  'medicaments.db',
  options: OpenDatabaseOptions(
    version: schemaVersion,
    onConfigure: configureDatabase,
    onCreate: createSchema,
  ),
);
