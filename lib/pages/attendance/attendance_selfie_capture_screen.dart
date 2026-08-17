import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class AttendanceSelfieCameraPage extends StatefulWidget {
  const AttendanceSelfieCameraPage({super.key});

  @override
  State<AttendanceSelfieCameraPage> createState() =>
      _AttendanceSelfieCameraPageState();
}

class _AttendanceSelfieCameraPageState
    extends State<AttendanceSelfieCameraPage> {
  CameraController? _controller;
  bool _loading = true;
  bool _permissionDenied = false;
  Timer? _autoCaptureTimer;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      if (_disposed || !mounted) return;

      // Ensure iOS lifecycle is stable
      await Future.delayed(const Duration(milliseconds: 350));
      if (_disposed || !mounted) return;

      var status = await Permission.camera.status;
      if (status.isDenied || status.isPermanentlyDenied) {
        status = await Permission.camera.request();
      }

      if (status.isDenied || status.isPermanentlyDenied) {
        if (!_disposed && mounted) {
          setState(() {
            _loading = false;
            _permissionDenied = true;
          });
        }
        return;
      }

      final cameras = await availableCameras();
      if (_disposed || !mounted) return;

      if (cameras.isEmpty) {
        debugPrint("No cameras found on device");
        setState(() => _loading = false);
        return;
      }

      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (_disposed || !mounted) {
        await controller.dispose();
        return;
      }

      _controller = controller;

      // 1. Stop loading and show the preview framework
      setState(() {
        _loading = false;
        _permissionDenied = false;
      });

      // 2. START THE TIMER HERE:
      // Now that _loading is false, the preview screen is active.
      // The user gets a full 5 seconds from this visual moment.
      _autoCaptureTimer = Timer(const Duration(seconds: 5), () {
        if (_disposed || !mounted) return;
        _takePicture();
      });
    } catch (e) {
      if (!_disposed && mounted) {
        debugPrint("Camera init failed: $e");
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _takePicture() async {
    if (_disposed || !mounted) return;
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isTakingPicture) return;

    try {
      final file = await c.takePicture();
      if (_disposed || !mounted) return;
      Navigator.of(context).pop(file);
    } on CameraException catch (e) {
      debugPrint('CameraException: $e');
      if (!_disposed && mounted) Navigator.of(context).pop();
    } on StateError catch (e) {
      debugPrint('StateError: $e');
      if (!_disposed && mounted) Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Unknown error: $e');
      if (!_disposed && mounted) Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _autoCaptureTimer?.cancel();
    _autoCaptureTimer = null;
    final c = _controller;
    _controller = null;
    Future.microtask(() async {
      try {
        await c?.dispose();
      } catch (_) {}
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_permissionDenied || _controller == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: Colors.white54,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Camera permission is required\nfor attendance selfies.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => openAppSettings(),
                child: const Text('Open Settings'),
              ),
            ],
          ),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    final previewRatio = _controller!.value.aspectRatio;

    return Scaffold(
      backgroundColor: Colors.black,
      body: ClipRect(
        child: OverflowBox(
          maxHeight: size.height,
          maxWidth: size.height * previewRatio,
          child: CameraPreview(_controller!),
        ),
      ),
    );
  }
}
