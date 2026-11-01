import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/network/api_constants.dart';
import '../models/detection_model.dart';
import 'dashboard_screen.dart';
import 'violation_review_screen.dart';

class DetectionResultScreen extends StatelessWidget {
  final DetectionRecordModel result;

  const DetectionResultScreen({super.key, required this.result});

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLIANT':
        return AppTheme.successGreen;
      case 'POTENTIAL_VIOLATION':
        return AppTheme.dangerRed;
      case 'REQUIRES_REVIEW':
        return AppTheme.warningOrange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(result.overallStatus);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Analysis Results'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
            (route) => false,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(
                    result.overallStatus == 'COMPLIANT' ? Icons.check_circle : Icons.warning_amber_rounded,
                    color: statusColor,
                    size: 36,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.overallStatus.replaceAll('_', ' '),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Overall AI Confidence: ${(result.overallConfidence * 100).toStringAsFixed(1)}%',
                          style: TextStyle(color: Colors.grey[800], fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Demo Mode Disclaimer Banner
            if (result.isDemoMode)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Demo Mode: Predictions are simulated demonstration results.',
                        style: TextStyle(color: Colors.amber.shade900, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            // Annotated Output / Image
            Container(
              height: 280,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: result.annotatedImagePath != null
                    ? Image.network(
                        '${AppConstants.aiServiceUrl}${result.annotatedImagePath}',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Image.network(
                          '${AppConstants.baseUrl}/${result.originalImagePath}',
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, size: 48)),
                        ),
                      )
                    : Image.network(
                        '${AppConstants.baseUrl}/${result.originalImagePath}',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Center(child: Icon(Icons.image, size: 48)),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Detected Objects Section
            const Text(
              'Detected Uniform Components',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryNavy),
            ),
            const SizedBox(height: 10),

            ...result.detections.map((det) {
              final isFound = det.status == 'DETECTED';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      isFound ? Icons.check_circle_outline : Icons.cancel_outlined,
                      color: isFound ? AppTheme.successGreen : AppTheme.dangerRed,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        det.className.replaceAll('_', ' ').toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                    Text(
                      '${(det.confidence * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isFound ? AppTheme.successGreen : AppTheme.dangerRed,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 24),

            // Action Button
            if (result.overallStatus == 'POTENTIAL_VIOLATION')
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
                icon: const Icon(Icons.gavel),
                label: const Text('Proceed to Violation Review'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ViolationReviewScreen()),
                  );
                },
              )
            else
              ElevatedButton.icon(
                icon: const Icon(Icons.done),
                label: const Text('Back to Dashboard'),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                    (route) => false,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
