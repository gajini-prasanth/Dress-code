import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_theme.dart';
import '../providers/detection_provider.dart';
import 'detection_result_screen.dart';

class DetectionHistoryScreen extends StatefulWidget {
  const DetectionHistoryScreen({super.key});

  @override
  State<DetectionHistoryScreen> createState() => _DetectionHistoryScreenState();
}

class _DetectionHistoryScreenState extends State<DetectionHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DetectionProvider>(context, listen: false).fetchHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<DetectionProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detection Log History')),
      body: prov.history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text('No Detections Found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Perform student uniform scans to generate history', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: prov.history.length,
              itemBuilder: (context, index) {
                final item = prov.history[index];
                final isCompliant = item.overallStatus == 'COMPLIANT';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (isCompliant ? AppTheme.successGreen : AppTheme.dangerRed).withOpacity(0.15),
                      child: Icon(
                        isCompliant ? Icons.check : Icons.warning,
                        color: isCompliant ? AppTheme.successGreen : AppTheme.dangerRed,
                      ),
                    ),
                    title: Text(item.studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${item.overallStatus.replaceAll('_', ' ')} • ${DateFormat('dd MMM yyyy, hh:mm a').format(item.createdAt)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetectionResultScreen(result: item),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

