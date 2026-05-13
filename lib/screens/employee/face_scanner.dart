import 'package:flutter/material.dart';

class FaceScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ovalRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.6,
      height: size.height * 0.8,
    );

    // Use accentGold (0xFFBFA584) from the new color scheme
    final paint = Paint()
      ..color = const Color(0xFFBFA584)
          .withOpacity(0.5) // accentGold with opacity
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 20);

    canvas.drawOval(ovalRect, paint);

    final scanY = (DateTime.now().millisecond / 1000) * size.height;
    final linePaint = Paint()
      ..color =
          const Color(0xFFBFA584) // accentGold
      ..strokeWidth = 3;

    canvas.drawLine(
      Offset(ovalRect.left, scanY % ovalRect.bottom),
      Offset(ovalRect.right, scanY % ovalRect.bottom),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
