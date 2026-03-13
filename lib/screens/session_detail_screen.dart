import 'package:flutter/material.dart';
import '../models/session_record.dart';

class SessionDetailScreen extends StatelessWidget {
  final SessionRecord session;

  const SessionDetailScreen({Key? key, required this.session}) : super(key: key);

  String _getMoodText(int mood) {
    switch (mood) {
      case 1:
        return 'Very Negative (😡)';
      case 2:
        return 'Negative (🙁)';
      case 3:
        return 'Neutral (😐)';
      case 4:
        return 'Positive (🙂)';
      case 5:
        return 'Very Positive (😄)';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Session Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Check-in Section
            _buildSectionCard(
              title: '📍 Check-in Details',
              children: [
                _buildInfoRow('Date', session.checkIn.formattedTime),
                _buildInfoRow('Student ID', session.checkIn.studentId),
                _buildInfoRow('GPS Latitude', session.checkIn.gpsLatitude.toString()),
                _buildInfoRow('GPS Longitude', session.checkIn.gpsLongitude.toString()),
                _buildInfoRow('QR Code', session.checkIn.qrCodeData),
                _buildInfoRow('Pre-class Mood', _getMoodText(session.checkIn.preMood)),
                const Divider(),
                _buildInfoSection('Previous Topic', session.checkIn.previousTopic),
                _buildInfoSection('Expected Topic', session.checkIn.expectedTopic),
              ],
            ),
            const SizedBox(height: 16),

            // Check-out Section
            if (session.isCompleted)
              _buildSectionCard(
                title: '✅ Check-out Details',
                children: [
                  _buildInfoRow('Date', session.checkOut!.formattedTime),
                  _buildInfoRow('GPS Latitude', session.checkOut!.gpsLatitude.toString()),
                  _buildInfoRow('GPS Longitude', session.checkOut!.gpsLongitude.toString()),
                  _buildInfoRow('QR Code', session.checkOut!.qrCodeData),
                  const Divider(),
                  _buildInfoSection('What You Learned', session.checkOut!.learnedTopics),
                  _buildInfoSection('Feedback', session.checkOut!.classFeedback),
                ],
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const Text(
                  '⚠️ This session has not been completed yet.\nPlease complete the check-out process.',
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 24),

            // Session Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: session.isCompleted ? Colors.green.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: session.isCompleted ? Colors.green.shade300 : Colors.orange.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    session.isCompleted ? Icons.check_circle : Icons.schedule,
                    color: session.isCompleted ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    session.isCompleted ? 'Session Completed' : 'Session In Progress',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: session.isCompleted ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(content),
          ),
        ],
      ),
    );
  }
}
