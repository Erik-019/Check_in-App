import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../models/session_record.dart';
import 'check_in_screen.dart';
import 'session_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DatabaseService _dbService;
  int _totalSessions = 0;
  int _completedSessions = 0;

  @override
  void initState() {
    super.initState();
    // Only initialize DatabaseService on non-web platforms
    if (!kIsWeb) {
      _dbService = DatabaseService();
    }
    _loadStats();
  }

  Future<void> _loadStats() async {
    // Skip loading from local database on web (SQLite not supported)
    if (kIsWeb) {
      setState(() {
        _totalSessions = 0;
        _completedSessions = 0;
      });
      return;
    }
    
    try {
      final sessions = await _dbService.getAllSessions();
      setState(() {
        _totalSessions = sessions.length;
        _completedSessions = sessions.where((s) => s.isCompleted).length;
      });
    } catch (e) {
      print('Error loading stats: $e');
    }
  }

  String get _moodEmoji {
    if (_totalSessions == 0) return '😊';
    final completionRate = _completedSessions / _totalSessions;
    if (completionRate >= 0.8) return '😄';
    if (completionRate >= 0.6) return '🙂';
    if (completionRate >= 0.4) return '😐';
    return '🙁';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Class Check-in'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Stats Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      _moodEmoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your Session Stats',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text(
                              _totalSessions.toString(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1976D2),
                              ),
                            ),
                            const Text('Total Sessions'),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              _completedSessions.toString(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF388E3C),
                              ),
                            ),
                            const Text('Completed'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Check-in Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CheckInScreen()),
                );
              },
              icon: const Icon(Icons.login, size: 24),
              label: const Text(
                'Start Class Check-in',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            // History Button
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SessionHistoryScreen()),
                );
              },
              icon: const Icon(Icons.history, size: 24),
              label: const Text(
                'View Session History',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: const Color(0xFF1976D2),
              ),
            ),
            const SizedBox(height: 24),
            // Information Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: const Text(
                '''📌 Remember:
• Allow GPS access for location tracking
• Scan the QR code when prompted
• Fill out your reflection honestly
• Complete checkout at the end of class

Your data is stored locally and can be synced to the cloud.''',
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
