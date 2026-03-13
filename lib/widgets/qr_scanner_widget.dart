import 'package:flutter/material.dart';

class QrScannerWidget extends StatefulWidget {
  final Function(String) onQrDetected;
  final String? scannedCode;

  const QrScannerWidget({
    Key? key,
    required this.onQrDetected,
    this.scannedCode,
  }) : super(key: key);

  @override
  State<QrScannerWidget> createState() => _QrScannerWidgetState();
}

class _QrScannerWidgetState extends State<QrScannerWidget> {
  final _qrInputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.scannedCode != null) {
      _qrInputController.text = widget.scannedCode!;
    }
  }

  @override
  void didUpdateWidget(QrScannerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scannedCode != null && widget.scannedCode != oldWidget.scannedCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _qrInputController.text = widget.scannedCode!;
        }
      });
    }
  }

  void _showQrDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scan QR Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                children: [
                  Icon(Icons.qr_code_2, size: 80, color: Colors.blue),
                  SizedBox(height: 16),
                  Text('Point your camera at the QR code'),
                  SizedBox(height: 8),
                  Text(
                    'In a real app, this would open the device camera with QR scanner library (qr_code_scanner or mobile_scanner).',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _qrInputController,
              decoration: InputDecoration(
                labelText: 'Or enter QR code manually',
                prefixIcon: const Icon(Icons.edit),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              if (_qrInputController.text.isNotEmpty) {
                widget.onQrDetected(_qrInputController.text);
                Navigator.pop(context);
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _qrInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📱 QR Code Scan', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (widget.scannedCode == null || widget.scannedCode!.isEmpty)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showQrDialog,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan QR Code'),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('QR Code Scanned', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text(
                                widget.scannedCode!,
                                style: const TextStyle(fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _showQrDialog,
                      child: const Text('Scan Again'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
