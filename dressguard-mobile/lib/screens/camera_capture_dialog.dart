import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'dart:async';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import '../core/theme/app_theme.dart';

// Conditional import for Web HTML MediaStream
import 'camera_web_helper.dart' if (dart.library.io) 'camera_stub_helper.dart';

class CameraCaptureDialog extends StatefulWidget {
  const CameraCaptureDialog({super.key});

  @override
  State<CameraCaptureDialog> createState() => _CameraCaptureDialogState();
}

class _CameraCaptureDialogState extends State<CameraCaptureDialog> {
  final CameraPlatformHelper _helper = CameraPlatformHelper();
  bool _isInitialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCamera();
  }

  Future<void> _startCamera() async {
    try {
      await _helper.init();
      setState(() => _isInitialized = true);
    } catch (e) {
      setState(() => _error = 'Camera hardware access denied or not found: $e');
    }
  }

  @override
  void dispose() {
    _helper.dispose();
    super.dispose();
  }

  void _capture() async {
    try {
      final bytes = await _helper.takeSnapshot();
      if (bytes != null && mounted) {
        Navigator.pop(context, bytes);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to snapshot: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.videocam, color: AppTheme.accentSky),
                    SizedBox(width: 8),
                    Text(
                      'Live Camera Scanner',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 360,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.videocam_off, color: Colors.red, size: 48),
                              const SizedBox(height: 8),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () async {
                                  // Fallback to file picker
                                  final picker = ImagePicker();
                                  final img = await picker.pickImage(source: ImageSource.gallery);
                                  if (img != null) {
                                    final bytes = await img.readAsBytes();
                                    if (mounted) Navigator.pop(context, bytes);
                                  }
                                },
                                child: const Text('Select Photo From Device'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : !_isInitialized
                        ? const Center(child: CircularProgressIndicator(color: Colors.white))
                        : _helper.buildPreviewWidget(),
              ),
            ),
            const SizedBox(height: 20),
            if (_error == null && _isInitialized)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentSky,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Capture Photograph', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: _capture,
              ),
          ],
        ),
      ),
    );
  }
}

