import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/session_record.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/firebase_service.dart';
import '../widgets/mood_selector.dart';
import '../widgets/qr_scanner_widget.dart';
import 'finish_class_screen.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({Key? key}) : super(key: key);

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  late DatabaseService _dbService;
  final LocationService _locationService = LocationService();

  final _studentIdController = TextEditingController(text: 'STU001');
  final _previousTopicController = TextEditingController();
  final _expectedTopicController = TextEditingController();

  int _selectedMood = 3;
  String? _qrCodeData;
  double? _latitude;
  double? _longitude;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    // Only initialize DatabaseService on non-web platforms
    if (!kIsWeb) {
      _dbService = DatabaseService();
    }
    _getLocation();
  }

  Future<void> _getLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
        });
      } else {
        _showErrorSnackBar('Failed to get GPS location. Check permissions.');
      }
    } catch (e) {
      _showErrorSnackBar('Error: ${e.toString()}');
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _handleCheckIn() async {
    // Validation
    if (_studentIdController.text.isEmpty) {
      _showErrorSnackBar('Please enter Student ID');
      return;
    }
    if (_previousTopicController.text.isEmpty) {
      _showErrorSnackBar('Please enter previous topic');
      return;
    }
    if (_expectedTopicController.text.isEmpty) {
      _showErrorSnackBar('Please enter expected topic');
      return;
    }
    if (_qrCodeData == null || _qrCodeData!.isEmpty) {
      _showErrorSnackBar('Please scan QR code');
      return;
    }
    if (_latitude == null || _longitude == null) {
      _showErrorSnackBar('GPS location not available');
      return;
    }

    // Create Check-in record
    final checkInRecord = CheckInRecord(
      checkInId: const Uuid().v4(),
      studentId: _studentIdController.text,
      checkInTimestamp: DateTime.now(),
      gpsLatitude: _latitude!,
      gpsLongitude: _longitude!,
      qrCodeData: _qrCodeData!,
      previousTopic: _previousTopicController.text,
      expectedTopic: _expectedTopicController.text,
      preMood: _selectedMood,
    );

    // Save to database
    try {
      // Save to local SQLite only on mobile/desktop (not on web)
      if (!kIsWeb) {
        await _dbService.insertCheckIn(checkInRecord);
        _showSuccessSnackBar('Check-in saved locally!');
      }

      // Sync to Firebase (works on all platforms including web)
      try {
        final firebaseService = FirebaseService();
        if (firebaseService.isInitialized) {
          firebaseService.syncCheckIn(checkInRecord);
          _showSuccessSnackBar('Synced to cloud!');
        }
      } catch (e) {
        print('Firebase sync error (non-blocking): $e');
      }

      // Navigate to Finish Class Screen
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => FinishClassScreen(checkInRecord: checkInRecord),
          ),
        );
      }
    } catch (e) {
      _showErrorSnackBar('Error saving check-in: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _previousTopicController.dispose();
    _expectedTopicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Cancel Check-in?'),
              content: const Text('Are you sure you want to cancel? Your data will not be saved.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('NO')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('YES')),
              ],
            )) ??
            false;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Check-in to Class')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step indicator
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Step 1: Check-in 📍',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),

              // Student ID
              TextField(
                controller: _studentIdController,
                decoration: InputDecoration(
                  labelText: 'Student ID',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),

              // GPS Location
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📍 GPS Location', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (_isLoadingLocation)
                        const Center(child: CircularProgressIndicator())
                      else if (_latitude != null && _longitude != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Latitude: $_latitude'),
                            Text('Longitude: $_longitude'),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _getLocation,
                                child: const Text('Refresh Location'),
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Location not available'),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _getLocation,
                                child: const Text('Get Location'),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // QR Code Scanner
              QrScannerWidget(
                onQrDetected: (qrCode) {
                  setState(() => _qrCodeData = qrCode);
                },
                scannedCode: _qrCodeData,
              ),
              const SizedBox(height: 16),

              // Previous Topic
              TextField(
                controller: _previousTopicController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'What topic was covered in the previous class?',
                  prefixIcon: const Icon(Icons.school),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),

              // Expected Topic
              TextField(
                controller: _expectedTopicController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'What topic do you expect to learn today?',
                  prefixIcon: const Icon(Icons.lightbulb),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),

              // Mood Selector
              MoodSelector(
                selectedMood: _selectedMood,
                onMoodChanged: (mood) => setState(() => _selectedMood = mood),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton.icon(
                onPressed: _handleCheckIn,
                icon: const Icon(Icons.check_circle),
                label: const Text('Complete Check-in'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
