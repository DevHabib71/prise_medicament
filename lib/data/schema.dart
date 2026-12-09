import 'package:sqflite_common/sqlite_api.dart';

const schemaVersion = 1;

Future<void> configureDatabase(Database db) async {
  await db.execute('PRAGMA foreign_keys = ON');
}

Future<void> createSchema(Database db, int version) async {
  await db.execute('''
    CREATE TABLE utilisateur (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nom TEXT NOT NULL,
      date_naissance TEXT NOT NULL
    )''');
  await db.execute('''
    CREATE TABLE medicament (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      utilisateur_id INTEGER NOT NULL REFERENCES utilisateur(id) ON DELETE CASCADE,
      nom TEXT NOT NULL,
      dosage TEXT NOT NULL,
      forme TEXT NOT NULL,
      photo BLOB,
      stock REAL,
      seuil_alerte REAL,
      unites_par_prise REAL NOT NULL DEFAULT 1
    )''');
  await db.execute('''
    CREATE TABLE planification (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      medicament_id INTEGER NOT NULL REFERENCES medicament(id) ON DELETE CASCADE,
      frequence TEXT NOT NULL,
      heures TEXT NOT NULL,
      jours TEXT NOT NULL,
      intervalle_heures INTEGER,
      date_debut TEXT NOT NULL,
      date_fin TEXT,
      consigne_repas TEXT NOT NULL,
      valide_depuis INTEGER NOT NULL,
      genere_jusqua INTEGER
    )''');
  await db.execute('''
    CREATE TABLE prise (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      planification_id INTEGER NOT NULL REFERENCES planification(id) ON DELETE CASCADE,
      date_heure_prevue INTEGER NOT NULL,
      statut TEXT NOT NULL,
      date_heure_reelle INTEGER,
      reporte_a INTEGER,
      quantite_deduite REAL NOT NULL DEFAULT 0,
      UNIQUE (planification_id, date_heure_prevue)
    )''');
  await db.execute('CREATE INDEX idx_prise_date ON prise(date_heure_prevue)');
  await db.execute('''
    CREATE TABLE rendez_vous (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      utilisateur_id INTEGER NOT NULL REFERENCES utilisateur(id) ON DELETE CASCADE,
      medecin TEXT NOT NULL,
      date_heure INTEGER NOT NULL,
      lieu TEXT NOT NULL,
      note TEXT NOT NULL
    )''');
}
