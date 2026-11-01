// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';

class CameraPlatformHelper {
  html.VideoElement? _videoElement;
  html.MediaStream? _stream;
  final String _viewType = 'webcam-view-${DateTime.now().millisecondsSinceEpoch}';

  Future<void> init() async {
    _videoElement = html.VideoElement()
      ..autoplay = true
      ..muted = true
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'cover';

    final mediaDevices = html.window.navigator.mediaDevices;
    if (mediaDevices == null) {
      throw Exception('mediaDevices not available in browser');
    }

    _stream = await mediaDevices.getUserMedia({'video': true, 'audio': false});
    _videoElement!.srcObject = _stream;

    // Register web view factory
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _videoElement!,
    );
  }

  void dispose() {
    try {
      _stream?.getTracks().forEach((track) => track.stop());
    } catch (_) {}
  }

  Future<Uint8List?> takeSnapshot() async {
    if (_videoElement == null) return null;
    final canvas = html.CanvasElement(
      width: _videoElement!.videoWidth > 0 ? _videoElement!.videoWidth : 640,
      height: _videoElement!.videoHeight > 0 ? _videoElement!.videoHeight : 480,
    );
    final ctx = canvas.context2D;
    ctx.drawImage(_videoElement!, 0, 0);

    final dataUrl = canvas.toDataUrl('image/jpeg', 0.90);
    final base64String = dataUrl.split(',').last;
    return base64Decode(base64String);
  }

  Widget buildPreviewWidget() {
    return HtmlElementView(viewType: _viewType);
  }
}

