import 'package:intl/intl.dart';

class CheckInRecord {
  final String checkInId;
  final String studentId;
  final DateTime checkInTimestamp;
  final double gpsLatitude;
  final double gpsLongitude;
  final String qrCodeData;
  final String previousTopic;
  final String expectedTopic;
  final int preMood; // 1-5

  CheckInRecord({
    required this.checkInId,
    required this.studentId,
    required this.checkInTimestamp,
    required this.gpsLatitude,
    required this.gpsLongitude,
    required this.qrCodeData,
    required this.previousTopic,
    required this.expectedTopic,
    required this.preMood,
  });

  // Convert to JSON for Firebase/local storage
  Map<String, dynamic> toJson() {
    return {
      'checkInId': checkInId,
      'studentId': studentId,
      'checkInTimestamp': checkInTimestamp.toIso8601String(),
      'gpsLatitude': gpsLatitude,
      'gpsLongitude': gpsLongitude,
      'qrCodeData': qrCodeData,
      'previousTopic': previousTopic,
      'expectedTopic': expectedTopic,
      'preMood': preMood,
    };
  }

  // Create from JSON
  factory CheckInRecord.fromJson(Map<String, dynamic> json) {
    return CheckInRecord(
      checkInId: json['checkInId'] ?? '',
      studentId: json['studentId'] ?? '',
      checkInTimestamp: DateTime.parse(json['checkInTimestamp'] ?? DateTime.now().toIso8601String()),
      gpsLatitude: (json['gpsLatitude'] as num).toDouble(),
      gpsLongitude: (json['gpsLongitude'] as num).toDouble(),
      qrCodeData: json['qrCodeData'] ?? '',
      previousTopic: json['previousTopic'] ?? '',
      expectedTopic: json['expectedTopic'] ?? '',
      preMood: json['preMood'] ?? 3,
    );
  }

  // Copy with method
  CheckInRecord copyWith({
    String? checkInId,
    String? studentId,
    DateTime? checkInTimestamp,
    double? gpsLatitude,
    double? gpsLongitude,
    String? qrCodeData,
    String? previousTopic,
    String? expectedTopic,
    int? preMood,
  }) {
    return CheckInRecord(
      checkInId: checkInId ?? this.checkInId,
      studentId: studentId ?? this.studentId,
      checkInTimestamp: checkInTimestamp ?? this.checkInTimestamp,
      gpsLatitude: gpsLatitude ?? this.gpsLatitude,
      gpsLongitude: gpsLongitude ?? this.gpsLongitude,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      previousTopic: previousTopic ?? this.previousTopic,
      expectedTopic: expectedTopic ?? this.expectedTopic,
      preMood: preMood ?? this.preMood,
    );
  }

  String get formattedTime => DateFormat('yyyy-MM-dd HH:mm:ss').format(checkInTimestamp);
}

class CheckOutRecord {
  final String checkOutId;
  final String checkInId;
  final DateTime checkOutTimestamp;
  final double gpsLatitude;
  final double gpsLongitude;
  final String qrCodeData;
  final String learnedTopics;
  final String classFeedback;

  CheckOutRecord({
    required this.checkOutId,
    required this.checkInId,
    required this.checkOutTimestamp,
    required this.gpsLatitude,
    required this.gpsLongitude,
    required this.qrCodeData,
    required this.learnedTopics,
    required this.classFeedback,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'checkOutId': checkOutId,
      'checkInId': checkInId,
      'checkOutTimestamp': checkOutTimestamp.toIso8601String(),
      'gpsLatitude': gpsLatitude,
      'gpsLongitude': gpsLongitude,
      'qrCodeData': qrCodeData,
      'learnedTopics': learnedTopics,
      'classFeedback': classFeedback,
    };
  }

  // Create from JSON
  factory CheckOutRecord.fromJson(Map<String, dynamic> json) {
    return CheckOutRecord(
      checkOutId: json['checkOutId'] ?? '',
      checkInId: json['checkInId'] ?? '',
      checkOutTimestamp: DateTime.parse(json['checkOutTimestamp'] ?? DateTime.now().toIso8601String()),
      gpsLatitude: (json['gpsLatitude'] as num).toDouble(),
      gpsLongitude: (json['gpsLongitude'] as num).toDouble(),
      qrCodeData: json['qrCodeData'] ?? '',
      learnedTopics: json['learnedTopics'] ?? '',
      classFeedback: json['classFeedback'] ?? '',
    );
  }

  String get formattedTime => DateFormat('yyyy-MM-dd HH:mm:ss').format(checkOutTimestamp);
}

class SessionRecord {
  final CheckInRecord checkIn;
  final CheckOutRecord? checkOut;

  SessionRecord({
    required this.checkIn,
    this.checkOut,
  });

  bool get isCompleted => checkOut != null;
}
