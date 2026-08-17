import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with WidgetsBindingObserver {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );

  bool _isFlashOn = false;
  bool _isScanningProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state); // must be first

    if (state == AppLifecycleState.inactive) {
      controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      // Guard: only start if not already running/initializing
      if (!controller.value.isRunning) {
        controller.start();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    // If we are already processing a code, ignore new frames
    if (_isScanningProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;

    if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
      // Set flag to true immediately to block other detections
      setState(() {
        _isScanningProcessing = true;
      });

      final String code = barcodes.first.rawValue!;

      try {
        // 3. AWAIT the stop command.
        // This ensures the camera hardware releases BEFORE we navigate away.
        await controller.stop();
      } catch (e) {
        debugPrint("Error stopping camera: $e");
      }

      // 4. Check mounted before popping
      if (mounted) {
        Navigator.of(context).pop(code);
      }
    }
  }

  void _showManualEntryDialog(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final TextEditingController textController = TextEditingController();

    // Pause camera while dialog is open to save battery
    controller.stop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Enter Code Manually",
            style: textTheme.headlineMedium!.copyWith(
              color: colorScheme.primary,
              fontSize: 20,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "If the camera is broken or the QR code is unreadable, type the code below.",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.secondaryFixedDim, // Using your grey
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: "e.g., REWARD-123",
                  filled: true,
                  fillColor: colorScheme.secondaryContainer,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: TextStyle(color: colorScheme.onSecondaryContainer),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.start(); // Resume camera if they cancel
              },
              child: Text("Cancel", style: TextStyle(color: colorScheme.error)),
            ),
            ElevatedButton(
              onPressed: () {
                if (textController.text.trim().isNotEmpty) {
                  // Close dialog first
                  Navigator.of(context).pop();
                  // Close scanner screen and return value
                  Navigator.of(context).pop(textController.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                elevation: 0,
              ),
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    return Scaffold(
      backgroundColor: Colors.black, // Camera background is always black
      body: Stack(
        children: [
          // 1. The Camera View
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Camera not available",
                      style: TextStyle(color: Colors.white54),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _showManualEntryDialog(
                        context,
                        colorScheme,
                        textTheme,
                      ),
                      child: const Text("Enter Code Manually"),
                    ),
                  ],
                ),
              );
            },
          ),

          // 2. The Scanner Overlay (Darkened background with a cutout)
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(
                borderColor: colorScheme.primary, // Using your Purple
                borderRadius: 12,
                borderLength: 30,
                borderWidth: 6,
                cutOutSize: 300,
                overlayColor: Colors.black.withOpacity(
                  0.6,
                ), // Dim the surroundings
              ),
            ),
          ),

          // 3. UI Controls
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back Button
                      _buildCircleButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                        colorScheme: colorScheme,
                      ),

                      Text(
                        "Scan Reward",
                        style: textTheme.headlineMedium!.copyWith(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),

                      // Flash Toggle
                      _buildCircleButton(
                        icon: _isFlashOn ? Icons.flash_on : Icons.flash_off,
                        onTap: () async {
                          await controller.toggleTorch();
                          setState(() {
                            _isFlashOn = !_isFlashOn;
                          });
                        },
                        colorScheme: colorScheme,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Bottom Instructions & Manual Entry
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 40.0,
                    left: 24,
                    right: 24,
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Align the QR code within the frame",
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium!.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // THE MANUAL ENTRY BUTTON
                      // This ensures users with broken cameras can still proceed
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () => _showManualEntryDialog(
                            context,
                            colorScheme,
                            textTheme,
                          ),
                          icon: const Icon(Icons.keyboard),
                          label: const Text("Enter Code Manually"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            backgroundColor: Colors.black45,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper for top buttons
  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    required ColorScheme colorScheme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white24, // Translucent white for overlay
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

// Helper class for the overlay shape (standard implementation for QR scanners)
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderWidth = 10.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    Path getLeftTopPath(Rect rect) {
      return Path()
        ..moveTo(rect.left, rect.bottom)
        ..lineTo(rect.left, rect.top)
        ..lineTo(rect.right, rect.top);
    }

    return getLeftTopPath(rect)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final height = rect.height;
    final borderOffset = borderWidth / 2;
    final _cutOutSize = cutOutSize;
    final _borderLength = borderLength;
    final _borderWidth = borderWidth;

    final backgroundPaint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _borderWidth;

    final boxPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill;

    final cutOutRect = Rect.fromLTWH(
      width / 2 - _cutOutSize / 2 + borderOffset,
      height / 2 - _cutOutSize / 2 + borderOffset,
      _cutOutSize - borderOffset * 2,
      _cutOutSize - borderOffset * 2,
    );

    canvas
      ..saveLayer(rect, backgroundPaint)
      ..drawRect(rect, backgroundPaint)
      // Draw the cutout (clear the center)
      ..drawRRect(
        RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
        Paint()..blendMode = BlendMode.clear,
      )
      ..restore();

    final rRect = RRect.fromRectAndRadius(
      cutOutRect,
      Radius.circular(borderRadius),
    );

    // Draw the corners
    // Top Left
    canvas.drawPath(
      Path()
        ..moveTo(rRect.left, rRect.top + _borderLength)
        ..lineTo(rRect.left, rRect.top + borderRadius)
        ..arcToPoint(
          Offset(rRect.left + borderRadius, rRect.top),
          radius: Radius.circular(borderRadius),
        )
        ..lineTo(rRect.left + _borderLength, rRect.top),
      borderPaint,
    );

    // Top Right
    canvas.drawPath(
      Path()
        ..moveTo(rRect.right, rRect.top + _borderLength)
        ..lineTo(rRect.right, rRect.top + borderRadius)
        ..arcToPoint(
          Offset(rRect.right - borderRadius, rRect.top),
          radius: Radius.circular(borderRadius),
          clockwise: false,
        )
        ..lineTo(rRect.right - _borderLength, rRect.top),
      borderPaint,
    );

    // Bottom Right
    canvas.drawPath(
      Path()
        ..moveTo(rRect.right, rRect.bottom - _borderLength)
        ..lineTo(rRect.right, rRect.bottom - borderRadius)
        ..arcToPoint(
          Offset(rRect.right - borderRadius, rRect.bottom),
          radius: Radius.circular(borderRadius),
        )
        ..lineTo(rRect.right - _borderLength, rRect.bottom),
      borderPaint,
    );

    // Bottom Left
    canvas.drawPath(
      Path()
        ..moveTo(rRect.left, rRect.bottom - _borderLength)
        ..lineTo(rRect.left, rRect.bottom - borderRadius)
        ..arcToPoint(
          Offset(rRect.left + borderRadius, rRect.bottom),
          radius: Radius.circular(borderRadius),
          clockwise: false,
        )
        ..lineTo(rRect.left + _borderLength, rRect.bottom),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderWidth: borderWidth * t,
      overlayColor: overlayColor,
    );
  }
}
