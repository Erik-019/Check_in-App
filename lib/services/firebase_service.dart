import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/session_record.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  late FirebaseDatabase _database;
  late DatabaseReference _sessionsRef;

  factory FirebaseService() {
    return _instance;
  }

  FirebaseService._internal();

  // Initialize Firebase
  Future<void> initialize() async {
    try {
      // Initialize Firebase
      await Firebase.initializeApp();
      _database = FirebaseDatabase.instance;
      _sessionsRef = _database.ref().child('sessions');
      print('Firebase initialized successfully');
    } catch (e) {
      print('Firebase initialization error: $e');
      rethrow;
    }
  }

  // Check if Firebase is initialized
  bool get isInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Sync check-in to Firebase
  Future<void> syncCheckIn(CheckInRecord checkIn) async {
    try {
      if (!isInitialized) return;

      await _sessionsRef
          .child(checkIn.checkInId)
          .child('checkIn')
          .set(checkIn.toJson());
      print('Check-in synced to Firebase: ${checkIn.checkInId}');
    } catch (e) {
      print('Error syncing check-in: $e');
    }
  }

  // Sync check-out to Firebase
  Future<void> syncCheckOut(CheckOutRecord checkOut) async {
    try {
      if (!isInitialized) return;

      await _sessionsRef
          .child(checkOut.checkInId)
          .child('checkOut')
          .set(checkOut.toJson());
      print('Check-out synced to Firebase: ${checkOut.checkInId}');
    } catch (e) {
      print('Error syncing check-out: $e');
    }
  }

  // Retrieve all sessions from Firebase
  Future<List<SessionRecord>> getAllSessionsFromCloud() async {
    try {
      if (!isInitialized) return [];

      final snapshot = await _sessionsRef.get();
      if (!snapshot.exists) return [];

      List<SessionRecord> sessions = [];
      final data = snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, sessionData) {
          try {
            final sessionMap = Map<String, dynamic>.from(sessionData);
            if (sessionMap.containsKey('checkIn')) {
              final checkInData = Map<String, dynamic>.from(sessionMap['checkIn']);
              final checkIn = CheckInRecord.fromJson(checkInData);

              CheckOutRecord? checkOut;
              if (sessionMap.containsKey('checkOut')) {
                final checkOutData = Map<String, dynamic>.from(sessionMap['checkOut']);
                checkOut = CheckOutRecord.fromJson(checkOutData);
              }

              sessions.add(SessionRecord(checkIn: checkIn, checkOut: checkOut));
            }
          } catch (e) {
            print('Error parsing session $key: $e');
          }
        });
      }

      return sessions;
    } catch (e) {
      print('Error retrieving sessions from cloud: $e');
      return [];
    }
  }

  // Get single session from Firebase
  Future<SessionRecord?> getSessionFromCloud(String checkInId) async {
    try {
      if (!isInitialized) return null;

      final snapshot = await _sessionsRef.child(checkInId).get();
      if (!snapshot.exists) return null;

      final sessionData = Map<String, dynamic>.from(snapshot.value as Map);

      CheckInRecord? checkIn;
      CheckOutRecord? checkOut;

      if (sessionData.containsKey('checkIn')) {
        final checkInData = Map<String, dynamic>.from(sessionData['checkIn']);
        checkIn = CheckInRecord.fromJson(checkInData);
      }

      if (sessionData.containsKey('checkOut')) {
        final checkOutData = Map<String, dynamic>.from(sessionData['checkOut']);
        checkOut = CheckOutRecord.fromJson(checkOutData);
      }

      if (checkIn == null) return null;
      return SessionRecord(checkIn: checkIn, checkOut: checkOut);
    } catch (e) {
      print('Error retrieving session from cloud: $e');
      return null;
    }
  }

  // Sync entire session
  Future<void> syncSession(SessionRecord session) async {
    try {
      if (!isInitialized) return;

      await syncCheckIn(session.checkIn);
      if (session.checkOut != null) {
        await syncCheckOut(session.checkOut!);
      }
    } catch (e) {
      print('Error syncing session: $e');
    }
  }

  // Delete session
  Future<void> deleteSession(String checkInId) async {
    try {
      if (!isInitialized) return;

      await _sessionsRef.child(checkInId).remove();
      print('Session deleted from Firebase: $checkInId');
    } catch (e) {
      print('Error deleting session: $e');
    }
  }
}
