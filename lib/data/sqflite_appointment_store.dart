//Implements AppointmentStore on table appointments inside medibook.db
//Calls _factory.getDatabasesPath() (rather than the top-level helper) when path is null so injected factories such 
//as databaseFactoryFfi work cleanly

//strips any incoming id before inserting as required by the contract, and orders rows using sortNewestFirst from lib/variant.dart

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';
import '../variant.dart';

class SqfliteAppointmentStore implements AppointmentStore {
  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
      : _factory = factory ?? databaseFactory,
        _path = path;

  static const String _dbName = 'medibook.db';
  static const String _table = 'appointments';

  final DatabaseFactory _factory;
  final String? _path;
  Database? _db;

  Future<Database> _openDb() async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }

    final dbPath = _path ?? p.join(await _factory.getDatabasesPath(), _dbName);
    _db = await _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER NOT NULL,
              doctorName TEXT NOT NULL,
              patientName TEXT NOT NULL,
              phone TEXT NOT NULL,
              date TEXT NOT NULL,
              time TEXT NOT NULL,
              userEmail TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    return _db!;
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _openDb();
    final data = appointment.toMap()..remove('id');
    return db.insert(_table, data);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await _openDb();
    final order = sortNewestFirst ? 'DESC' : 'ASC';
    final rows = await db.query(
      _table,
      orderBy: 'date $order, time $order, id $order',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await _openDb();
    await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }
}