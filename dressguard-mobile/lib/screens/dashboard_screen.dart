import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import 'detection_screen.dart';
import 'student_list_screen.dart';
import 'violation_review_screen.dart';
import 'detection_history_screen.dart';
import 'staff_management_screen.dart';
import 'compliance_reports_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _summary = {
    'totalStudents': 0,
    'totalImagesAnalyzed': 0,
    'compliantDetections': 0,
    'potentialViolations': 0,
    'confirmedViolations': 0,
    'pendingReviews': 0,
  };

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient().dio.get(AppConstants.dashboardSummaryEndpoint);
      if (response.data['success'] == true) {
        setState(() {
          _summary = response.data['data'];
        });
      }
    } catch (e) {
      // Use fallback/cached state
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DressGuard AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchSummary,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSummary,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Greeting Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryNavy, Color(0xFF1E293B)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.accentSky.withOpacity(0.2),
                      radius: 26,
                      child: const Icon(Icons.person, color: AppTheme.accentSky, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, ${user?.fullName ?? "Staff Member"}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${user?.department ?? "Academic Staff"} • ${user?.role ?? "ROLE_STAFF"}',
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Monitoring Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryNavy),
              ),
              const SizedBox(height: 12),

              // KPI Metric Cards
              _isLoading
                  ? const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                  : GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildMetricCard('Total Students', '${_summary['totalStudents']}', Icons.school, Colors.blue),
                        _buildMetricCard('Images Analyzed', '${_summary['totalImagesAnalyzed']}', Icons.camera_alt, Colors.purple),
                        _buildMetricCard('Compliant', '${_summary['compliantDetections']}', Icons.check_circle, AppTheme.successGreen),
                        _buildMetricCard('Pending Review', '${_summary['pendingReviews']}', Icons.pending_actions, AppTheme.warningOrange),
                      ],
                    ),

              const SizedBox(height: 24),
              // Role-Specific Operations:
              // If ADMIN: Focus strictly on Reports & Oversight
              // If STAFF: Focus on Live AI Scanning, Violations, & Student Identification
              if (user?.role == 'ROLE_ADMIN') ...[
                const Text(
                  'Administrative Oversight & Reports',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryNavy),
                ),
                const SizedBox(height: 12),
                _buildActionTile(
                  title: 'Institutional Compliance Reports',
                  subtitle: 'View overall compliance rate, department stats, & violation patterns',
                  icon: Icons.insights,
                  color: Colors.blueGrey,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ComplianceReportsScreen())),
                ),
                _buildActionTile(
                  title: 'Staff Management',
                  subtitle: 'Add, view, and manage authorized faculty / staff accounts',
                  icon: Icons.admin_panel_settings,
                  color: Colors.deepPurple,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffManagementScreen())),
                ),
                _buildActionTile(
                  title: 'Detection History Log',
                  subtitle: 'Audit all historical AI detection decisions and confidence logs',
                  icon: Icons.history,
                  color: Colors.teal,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetectionHistoryScreen())),
                ),
              ] else ...[
                const Text(
                  'Staff Operations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryNavy),
                ),
                const SizedBox(height: 12),
                _buildActionTile(
                  title: 'Start AI Dress Code Scan',
                  subtitle: 'Enter student details (name, department, year) & capture photo',
                  icon: Icons.qr_code_scanner,
                  color: AppTheme.accentSky,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetectionScreen())),
                ),
                _buildActionTile(
                  title: 'Pending Violation Reviews',
                  subtitle: 'Verify flagged uniform anomalies and take disciplinary action',
                  icon: Icons.gavel,
                  color: AppTheme.warningOrange,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ViolationReviewScreen())),
                ),
                _buildActionTile(
                  title: 'Student Directory',
                  subtitle: 'Browse, register, and update student profiles',
                  icon: Icons.people_outline,
                  color: Colors.indigo,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentListScreen())),
                ),
                _buildActionTile(
                  title: 'Detection History Log',
                  subtitle: 'Inspect historical detection decisions and scores',
                  icon: Icons.history,
                  color: Colors.teal,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DetectionHistoryScreen())),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 22),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 2),
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

