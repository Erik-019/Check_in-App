import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/session_record.dart';
import '../services/database_service.dart';
import 'session_detail_screen.dart';

class SessionHistoryScreen extends StatefulWidget {
  const SessionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<SessionHistoryScreen> createState() => _SessionHistoryScreenState();
}

class _SessionHistoryScreenState extends State<SessionHistoryScreen> {
  late DatabaseService _dbService;
  late Future<List<SessionRecord>> _sessionsFuture;

  @override
  void initState() {
    super.initState();
    // Only initialize DatabaseService on non-web platforms
    if (!kIsWeb) {
      _dbService = DatabaseService();
      _sessionsFuture = _dbService.getAllSessions();
    } else {
      // On web, SQLite is not available, so return empty list
      _sessionsFuture = Future.value([]);
    }
  }

  void _refreshSessions() {
    setState(() {
      _sessionsFuture = kIsWeb 
        ? Future.value([])
        : _dbService.getAllSessions();
    });
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😡';
      case 2:
        return '🙁';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session History'),
        actions: [
          IconButton(
            onPressed: _refreshSessions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<SessionRecord>>(
        future: _sessionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshSessions,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final sessions = snapshot.data ?? [];

          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No sessions yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Start New Session'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refreshSessions(),
            child: ListView.builder(
              itemCount: sessions.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, index) {
                final session = sessions[index];
                return _buildSessionCard(context, session);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, SessionRecord session) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: ListTile(
        leading: Text(
          _getMoodEmoji(session.checkIn.preMood),
          style: const TextStyle(fontSize: 32),
        ),
        title: Text(
          'Session - ${session.checkIn.formattedTime}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Student: ${session.checkIn.studentId}'),
            Text('Expected: ${session.checkIn.expectedTopic}'),
            if (session.isCompleted)
              Chip(
                label: const Text('Completed'),
                backgroundColor: Colors.green.shade100,
                labelStyle: const TextStyle(color: Colors.green),
              )
            else
              Chip(
                label: const Text('In Progress'),
                backgroundColor: Colors.orange.shade100,
                labelStyle: const TextStyle(color: Colors.orange),
              ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SessionDetailScreen(session: session),
            ),
          );
        },
      ),
    );
  }
}
