import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/session_record.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'smart_checkin.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Create CheckIn table
    await db.execute('''
      CREATE TABLE check_in (
        checkInId TEXT PRIMARY KEY,
        studentId TEXT NOT NULL,
        checkInTimestamp TEXT NOT NULL,
        gpsLatitude REAL NOT NULL,
        gpsLongitude REAL NOT NULL,
        qrCodeData TEXT NOT NULL,
        previousTopic TEXT NOT NULL,
        expectedTopic TEXT NOT NULL,
        preMood INTEGER NOT NULL,
        syncedToFirebase INTEGER DEFAULT 0
      )
    ''');

    // Create CheckOut table
    await db.execute('''
      CREATE TABLE check_out (
        checkOutId TEXT PRIMARY KEY,
        checkInId TEXT NOT NULL,
        checkOutTimestamp TEXT NOT NULL,
        gpsLatitude REAL NOT NULL,
        gpsLongitude REAL NOT NULL,
        qrCodeData TEXT NOT NULL,
        learnedTopics TEXT NOT NULL,
        classFeedback TEXT NOT NULL,
        syncedToFirebase INTEGER DEFAULT 0,
        FOREIGN KEY (checkInId) REFERENCES check_in(checkInId)
      )
    ''');
  }

  // CheckIn operations
  Future<void> insertCheckIn(CheckInRecord record) async {
    final db = await database;
    await db.insert(
      'check_in',
      record.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CheckInRecord>> getAllCheckIns() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('check_in');
    return List.generate(maps.length, (i) => CheckInRecord.fromJson(maps[i]));
  }

  Future<CheckInRecord?> getCheckInById(String checkInId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'check_in',
      where: 'checkInId = ?',
      whereArgs: [checkInId],
    );
    if (maps.isEmpty) return null;
    return CheckInRecord.fromJson(maps.first);
  }

  // CheckOut operations
  Future<void> insertCheckOut(CheckOutRecord record) async {
    final db = await database;
    await db.insert(
      'check_out',
      record.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<CheckOutRecord?> getCheckOutByCheckInId(String checkInId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'check_out',
      where: 'checkInId = ?',
      whereArgs: [checkInId],
    );
    if (maps.isEmpty) return null;
    return CheckOutRecord.fromJson(maps.first);
  }

  // Session operations
  Future<List<SessionRecord>> getAllSessions() async {
    final db = await database;
    final List<Map<String, dynamic>> checkIns = await db.query('check_in', orderBy: 'checkInTimestamp DESC');
    
    List<SessionRecord> sessions = [];
    for (var checkInMap in checkIns) {
      final checkIn = CheckInRecord.fromJson(checkInMap);
      final checkOut = await getCheckOutByCheckInId(checkIn.checkInId);
      sessions.add(SessionRecord(checkIn: checkIn, checkOut: checkOut));
    }
    return sessions;
  }

  Future<void> deleteCheckIn(String checkInId) async {
    final db = await database;
    await db.delete('check_in', where: 'checkInId = ?', whereArgs: [checkInId]);
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('check_out');
    await db.delete('check_in');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
