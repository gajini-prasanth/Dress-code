import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/student_provider.dart';
import '../models/student_model.dart';
import 'detection_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).fetchStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<StudentProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Student Directory')),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, reg no, department...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    prov.fetchStudents();
                  },
                ),
              ),
              onSubmitted: (val) => prov.fetchStudents(query: val),
            ),
          ),

          // Student List View
          Expanded(
            child: prov.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: prov.students.length,
                    itemBuilder: (context, index) {
                      final s = prov.students[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.accentSky.withOpacity(0.15),
                            child: Text(
                              s.fullName.isNotEmpty ? s.fullName[0].toUpperCase() : 'S',
                              style: const TextStyle(color: AppTheme.accentSky, fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(s.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${s.registerNumber} • ${s.department} (${s.section})'),
                          trailing: IconButton(
                            icon: const Icon(Icons.camera_alt, color: AppTheme.accentSky),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetectionScreen(preselectedStudent: s),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

