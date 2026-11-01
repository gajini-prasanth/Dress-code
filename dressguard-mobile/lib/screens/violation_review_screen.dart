import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/violation_provider.dart';
import '../models/violation_model.dart';

class ViolationReviewScreen extends StatefulWidget {
  const ViolationReviewScreen({super.key});

  @override
  State<ViolationReviewScreen> createState() => _ViolationReviewScreenState();
}

class _ViolationReviewScreenState extends State<ViolationReviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ViolationProvider>(context, listen: false).fetchViolations(status: 'PENDING_REVIEW');
    });
  }

  void _showReviewDialog(ViolationModel violation) {
    final remarksController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Review: ${violation.violationCode}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Student: ${violation.studentName} (${violation.studentRegisterNumber})'),
              const SizedBox(height: 6),
              Text('Violation: ${violation.violationType.replaceAll('_', ' ')}'),
              const SizedBox(height: 16),
              TextField(
                controller: remarksController,
                decoration: const InputDecoration(
                  labelText: 'Staff Remarks / Action Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final prov = Provider.of<ViolationProvider>(context, listen: false);
                await prov.reviewViolation(violation.id, 'REJECTED', remarksController.text);
              },
              child: const Text('Reject (False Positive)', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
              onPressed: () async {
                Navigator.pop(context);
                final prov = Provider.of<ViolationProvider>(context, listen: false);
                await prov.reviewViolation(violation.id, 'APPROVED', remarksController.text);
              },
              child: const Text('Confirm Violation'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<ViolationProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Violation Reviews')),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.violations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_outlined, size: 64, color: Colors.green.shade400),
                      const SizedBox(height: 12),
                      const Text(
                        'No Pending Violations',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'All AI detections have been reviewed and resolved',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: prov.violations.length,
                  itemBuilder: (context, index) {
                    final v = prov.violations[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  v.violationCode,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.warningOrange.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    v.status.replaceAll('_', ' '),
                                    style: const TextStyle(
                                      color: AppTheme.warningOrange,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Text('Student: ${v.studentName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('Issue: ${v.violationType.replaceAll('_', ' ')}', style: const TextStyle(color: AppTheme.dangerRed)),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.rate_review, size: 18),
                                label: const Text('Review Decision'),
                                onPressed: () => _showReviewDialog(v),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

