import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/session_record.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart';
import '../services/location_service.dart';
import '../widgets/qr_scanner_widget.dart';
import 'home_screen.dart';

class FinishClassScreen extends StatefulWidget {
  final CheckInRecord checkInRecord;

  const FinishClassScreen({
    Key? key,
    required this.checkInRecord,
  }) : super(key: key);

  @override
  State<FinishClassScreen> createState() => _FinishClassScreenState();
}

class _FinishClassScreenState extends State<FinishClassScreen> {
  late DatabaseService _dbService;
  final LocationService _locationService = LocationService();

  final _learnedTopicsController = TextEditingController();
  final _feedbackController = TextEditingController();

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
        _showErrorSnackBar('Failed to get GPS location.');
      }
    } catch (e) {
      _showErrorSnackBar('Error: ${e.toString()}');
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _handleCheckOut() async {
    // Validation
    if (_learnedTopicsController.text.isEmpty) {
      _showErrorSnackBar('Please enter what you learned');
      return;
    }
    if (_feedbackController.text.isEmpty) {
      _showErrorSnackBar('Please provide feedback');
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

    // Create Check-out record
    final checkOutRecord = CheckOutRecord(
      checkOutId: const Uuid().v4(),
      checkInId: widget.checkInRecord.checkInId,
      checkOutTimestamp: DateTime.now(),
      gpsLatitude: _latitude!,
      gpsLongitude: _longitude!,
      qrCodeData: _qrCodeData!,
      learnedTopics: _learnedTopicsController.text,
      classFeedback: _feedbackController.text,
    );

    // Save to database
    try {
      // Save to local SQLite only on mobile/desktop (not on web)
      if (!kIsWeb) {
        await _dbService.insertCheckOut(checkOutRecord);
        _showSuccessSnackBar('Check-out saved locally!');
      }

      // Sync to Firebase (works on all platforms including web)
      try {
        final firebaseService = FirebaseService();
        if (firebaseService.isInitialized) {
          firebaseService.syncCheckOut(checkOutRecord);
          _showSuccessSnackBar('Synced to cloud!');
        }
      } catch (e) {
        print('Firebase sync error (non-blocking): $e');
      }

      // Navigate back to home
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      _showErrorSnackBar('Error saving check-out: ${e.toString()}');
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
    _learnedTopicsController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Cancel Check-out?'),
              content: const Text('Are you sure? Your check-in data is saved but this session won\'t be completed.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('NO')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('YES')),
              ],
            )) ??
            false;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Finish Class')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step indicator
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Step 2: Class Completion 🎓',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),

              // Session info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Student: ${widget.checkInRecord.studentId}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Check-in Time: ${widget.checkInRecord.formattedTime}'),
                    ],
                  ),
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

              // What was learned
              TextField(
                controller: _learnedTopicsController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'What did you learn today?',
                  hintText: 'Summarize the key topics covered...',
                  prefixIcon: const Icon(Icons.edit_note),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),

              // Feedback
              TextField(
                controller: _feedbackController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Feedback about the class/instructor',
                  hintText: 'Share your thoughts...',
                  prefixIcon: const Icon(Icons.comment),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton.icon(
                onPressed: _handleCheckOut,
                icon: const Icon(Icons.logout),
                label: const Text('Complete Session'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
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
