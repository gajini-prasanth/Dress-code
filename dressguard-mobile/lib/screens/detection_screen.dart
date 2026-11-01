import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import '../core/theme/app_theme.dart';
import '../providers/detection_provider.dart';
import '../providers/student_provider.dart';
import '../models/student_model.dart';
import 'detection_result_screen.dart';
import 'camera_capture_dialog.dart';

class DetectionScreen extends StatefulWidget {
  final StudentModel? preselectedStudent;

  const DetectionScreen({super.key, this.preselectedStudent});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  Uint8List? _selectedImageBytes;
  String _selectedImageName = 'capture.jpg';
  final ImagePicker _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _deptController = TextEditingController(text: 'Computer Science');
  String _selectedYear = 'First Year';
  final List<String> _years = ['First Year', 'Second Year', 'Third Year', 'Final Year'];

  @override
  void initState() {
    super.initState();
    if (widget.preselectedStudent != null) {
      _nameController.text = widget.preselectedStudent!.fullName;
      _deptController.text = widget.preselectedStudent!.department;
      if (_years.contains(widget.preselectedStudent!.className)) {
        _selectedYear = widget.preselectedStudent!.className;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  Future<void> _handleCameraPress() async {
    if (kIsWeb) {
      final capturedBytes = await showDialog<Uint8List>(
        context: context,
        builder: (ctx) => const CameraCaptureDialog(),
      );

      if (capturedBytes != null) {
        setState(() {
          _selectedImageBytes = capturedBytes;
          _selectedImageName = 'camera_capture_${DateTime.now().millisecondsSinceEpoch}.jpg';
        });
        return;
      }
    }

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = picked.name.isNotEmpty ? picked.name : 'camera.jpg';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera access not supported on this device. Opening gallery...'),
            duration: Duration(seconds: 2),
          ),
        );
        _pickGallery();
      }
    }
  }

  Future<void> _pickGallery() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = picked.name.isNotEmpty ? picked.name : 'gallery.jpg';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  void _runAnalysis() async {
    if (_selectedImageBytes == null) return;

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter student name')),
      );
      return;
    }

    final provider = Provider.of<DetectionProvider>(context, listen: false);
    final success = await provider.analyzeImageBytes(
      _selectedImageBytes!,
      _selectedImageName,
      studentId: widget.preselectedStudent?.id,
      studentName: _nameController.text.trim(),
      department: _deptController.text.trim(),
      year: _selectedYear,
    );

    if (success && mounted && provider.currentResult != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DetectionResultScreen(result: provider.currentResult!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detection = Provider.of<DetectionProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Staff: Student Dress Code Scan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Student Details Card (Name, Department, Year)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.person_pin, color: AppTheme.accentSky),
                      SizedBox(width: 8),
                      Text(
                        'Student Identification',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryNavy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Student Name Field
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Student Name *',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Department & Year Fields in Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _deptController,
                          decoration: const InputDecoration(
                            labelText: 'Department',
                            prefixIcon: Icon(Icons.domain),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedYear,
                              isExpanded: true,
                              items: _years.map((y) {
                                return DropdownMenuItem(value: y, child: Text(y, style: const TextStyle(fontSize: 14)));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedYear = val);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Image Preview or Placeholder Box
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: _selectedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        Text(
                          'No Photograph Selected',
                          style: TextStyle(color: Colors.grey[600], fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Capture live photo or upload from device',
                          style: TextStyle(color: Colors.grey[400], fontSize: 12),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),

            // Capture & Gallery Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentSky,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.videocam_outlined),
                    label: const Text('Live Camera'),
                    onPressed: _handleCameraPress,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery / File'),
                    onPressed: _pickGallery,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (detection.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  detection.errorMessage!,
                  style: const TextStyle(color: AppTheme.dangerRed, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),

            // Analyze Action
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: detection.isAnalyzing
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                detection.isAnalyzing ? 'Analyzing via YOLOv11...' : 'Analyze Dress Code',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: (_selectedImageBytes != null && !detection.isAnalyzing) ? _runAnalysis : null,
            ),
          ],
        ),
      ),
    );
  }
}
