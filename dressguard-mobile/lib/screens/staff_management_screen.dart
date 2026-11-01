import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/network/api_client.dart';

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  List<dynamic> _staffList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Future<void> _fetchStaff() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient().dio.get('/api/admin/staff');
      if (response.data['success'] == true) {
        setState(() {
          _staffList = response.data['data'] ?? [];
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load staff list: $e')),
      );
    }
    setState(() => _isLoading = false);
  }

  void _showAddStaffDialog() {
    final usernameController = TextEditingController();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController(text: 'password123');
    final deptController = TextEditingController(text: 'Computer Science');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Staff Member'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: deptController,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Temporary Password'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (usernameController.text.isEmpty || emailController.text.isEmpty) return;
              Navigator.pop(ctx);
              try {
                final res = await ApiClient().dio.post(
                  '/api/admin/staff',
                  data: {
                    'username': usernameController.text.trim(),
                    'fullName': nameController.text.trim(),
                    'email': emailController.text.trim(),
                    'department': deptController.text.trim(),
                    'password': passwordController.text.trim(),
                    'role': 'ROLE_STAFF',
                  },
                );
                if (res.data['success'] == true) {
                  _fetchStaff();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Staff member added successfully!')),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error adding staff: $e')),
                );
              }
            },
            child: const Text('Add Staff'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Add Staff',
            onPressed: _showAddStaffDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _staffList.isEmpty
              ? const Center(child: Text('No staff registered yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _staffList.length,
                  itemBuilder: (ctx, i) {
                    final staff = _staffList[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.accentSky.withValues(alpha: 0.15),
                          child: const Icon(Icons.badge, color: AppTheme.accentSky),
                        ),
                        title: Text(
                          staff['fullName'] ?? staff['username'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${staff['email']} • ${staff['department']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.dangerRed),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Remove Staff'),
                                content: Text('Are you sure you want to delete ${staff['fullName']}?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
                                    onPressed: () => Navigator.pop(c, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await ApiClient().dio.delete('/api/admin/staff/${staff['id']}');
                              _fetchStaff();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.accentSky,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Staff', style: TextStyle(color: Colors.white)),
        onPressed: _showAddStaffDialog,
      ),
    );
  }
}

