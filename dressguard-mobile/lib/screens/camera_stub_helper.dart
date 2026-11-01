import 'package:flutter/material.dart';
import 'dart:typed_data';

class CameraPlatformHelper {
  Future<void> init() async {}
  void dispose() {}
  Future<Uint8List?> takeSnapshot() async => null;
  Widget buildPreviewWidget() => const Center(child: Text('Camera available on mobile or web', style: TextStyle(color: Colors.white)));
}

