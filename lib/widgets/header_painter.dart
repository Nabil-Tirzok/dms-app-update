import 'package:flutter/material.dart';

enum CurveDirection { down, up }

class HeaderCurve extends StatelessWidget {
  final Color color;
  final double height;
  final double startYPercent;
  final double curveDepthPercent;
  final CurveDirection direction;

  const HeaderCurve({
    super.key,
    required this.color,
    this.height = 200,
    this.startYPercent = 0.75,
    this.curveDepthPercent = 0.25,
    this.direction = CurveDirection.down,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _HeaderCurvePainter(
          color: color,
          startYPercent: startYPercent,
          curveDepthPercent: curveDepthPercent,
          direction: direction,
        ),
      ),
    );
  }
}

class _HeaderCurvePainter extends CustomPainter {
  final Color color;
  final double startYPercent;
  final double curveDepthPercent;
  final CurveDirection direction;

  _HeaderCurvePainter({
    required this.color,
    required this.startYPercent,
    required this.curveDepthPercent,
    required this.direction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();

    double startY = size.height * startYPercent;
    double controlY = direction == CurveDirection.down
        ? startY + size.height * curveDepthPercent
        : startY - size.height * curveDepthPercent;

    // Start at top-left
    path.moveTo(0, 0);

    // Line down to curve start
    path.lineTo(0, startY);

    // Curve across
    path.quadraticBezierTo(size.width / 2, controlY, size.width, startY);

    // Line up to top-right
    path.lineTo(size.width, 0);

    // Close path
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
