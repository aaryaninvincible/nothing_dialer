import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static Database? _database;

  static Future<Database> get instance async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'nothing_dialer.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Contact custom overrides
        await db.execute('''
          CREATE TABLE contact_overrides (
            id TEXT PRIMARY KEY,
            isFavourite INTEGER DEFAULT 0,
            customWallpaperPath TEXT,
            fontCategory TEXT DEFAULT 'nothingDotMatrix',
            fontSize REAL DEFAULT 28.0,
            fontWeight INTEGER DEFAULT 600,
            textColorValue INTEGER DEFAULT -1,
            avatarShape TEXT DEFAULT 'circle'
          )
        ''');

        // Call log history
        await db.execute('''
          CREATE TABLE call_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phoneNumber TEXT NOT NULL,
            contactName TEXT,
            type TEXT NOT NULL,
            timestamp INTEGER NOT NULL,
            durationSeconds INTEGER DEFAULT 0,
            simSlot INTEGER DEFAULT 0
          )
        ''');

        // Call recording library
        await db.execute('''
          CREATE TABLE call_recordings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            contactName TEXT,
            phoneNumber TEXT NOT NULL,
            filePath TEXT NOT NULL,
            durationSeconds INTEGER DEFAULT 0,
            timestamp INTEGER NOT NULL,
            fileSize INTEGER DEFAULT 0,
            isSystemRecording INTEGER DEFAULT 0
          )
        ''');

        // Initial default sample call logs matching the mockup
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = today.subtract(const Duration(days: 1));

        await db.insert('call_logs', {
          'phoneNumber': '+91 98765 43210',
          'contactName': 'Anurag',
          'type': 'incoming',
          'timestamp': today.add(const Duration(hours: 10, minutes: 24)).millisecondsSinceEpoch,
          'durationSeconds': 184,
          'simSlot': 0,
        });
        await db.insert('call_logs', {
          'phoneNumber': '+91 98765 00001',
          'contactName': 'Mom',
          'type': 'outgoing',
          'timestamp': today.add(const Duration(hours: 9, minutes: 12)).millisecondsSinceEpoch,
          'durationSeconds': 92,
          'simSlot': 0,
        });
        await db.insert('call_logs', {
          'phoneNumber': '+91 98765 43210',
          'contactName': 'Aaryan',
          'type': 'missed',
          'timestamp': today.add(const Duration(hours: 8, minutes: 45)).millisecondsSinceEpoch,
          'durationSeconds': 0,
          'simSlot': 0,
        });
        await db.insert('call_logs', {
          'phoneNumber': '+91 98765 22222',
          'contactName': 'Udit',
          'type': 'outgoing',
          'timestamp': today.subtract(const Duration(hours: 5)).millisecondsSinceEpoch,
          'durationSeconds': 145,
          'simSlot': 1,
        });
        await db.insert('call_logs', {
          'phoneNumber': '+91 98765 11111',
          'contactName': 'Rohit',
          'type': 'incoming',
          'timestamp': yesterday.add(const Duration(hours: 18, minutes: 12)).millisecondsSinceEpoch,
          'durationSeconds': 67,
          'simSlot': 0,
        });
        await db.insert('call_logs', {
          'phoneNumber': '+91 99887 66554',
          'contactName': 'Kashish',
          'type': 'outgoing',
          'timestamp': yesterday.add(const Duration(hours: 16, minutes: 21)).millisecondsSinceEpoch,
          'durationSeconds': 210,
          'simSlot': 0,
        });
        await db.insert('call_logs', {
          'phoneNumber': '+91 91234 56789',
          'contactName': 'Abhishek',
          'type': 'missed',
          'timestamp': yesterday.add(const Duration(hours: 15, minutes: 18)).millisecondsSinceEpoch,
          'durationSeconds': 0,
          'simSlot': 1,
        });

        // Initial call recordings matching mockup
        await db.insert('call_recordings', {
          'title': 'Anurag',
          'contactName': 'Anurag',
          'phoneNumber': '+91 98765 43210',
          'filePath': 'assets/recordings/anurag_call.m4a',
          'durationSeconds': 261,
          'timestamp': today.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
          'fileSize': 1024000,
          'isSystemRecording': 0,
        });
        await db.insert('call_recordings', {
          'title': '+91 91234 56789',
          'contactName': '',
          'phoneNumber': '+91 91234 56789',
          'filePath': 'assets/recordings/call_91234.m4a',
          'durationSeconds': 75,
          'timestamp': today.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
          'fileSize': 512000,
          'isSystemRecording': 0,
        });
        await db.insert('call_recordings', {
          'title': 'Mom',
          'contactName': 'Mom',
          'phoneNumber': '+91 98765 00001',
          'filePath': 'assets/recordings/mom_call.m4a',
          'durationSeconds': 188,
          'timestamp': today.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
          'fileSize': 840000,
          'isSystemRecording': 0,
        });
        await db.insert('call_recordings', {
          'title': 'Aaryan',
          'contactName': 'Aaryan',
          'phoneNumber': '+91 98765 43210',
          'filePath': 'assets/recordings/aaryan_call.m4a',
          'durationSeconds': 332,
          'timestamp': today.subtract(const Duration(days: 4)).millisecondsSinceEpoch,
          'fileSize': 1400000,
          'isSystemRecording': 0,
        });
        await db.insert('call_recordings', {
          'title': 'Rohit',
          'contactName': 'Rohit',
          'phoneNumber': '+91 98765 11111',
          'filePath': 'assets/recordings/rohit_call.m4a',
          'durationSeconds': 134,
          'timestamp': today.subtract(const Duration(days: 5)).millisecondsSinceEpoch,
          'fileSize': 620000,
          'isSystemRecording': 0,
        });
      },
    );
  }
}
