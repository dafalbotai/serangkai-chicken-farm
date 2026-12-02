import 'package:material_ui/material_ui.dart';

/// Ikon vector stroke-based gaya https://lucide.dev (viewBox 0 0 24 24, strokeWidth 2).
enum LucideGlyph {
  home,
  clipboardList,
  scale,
  bellRing,
  user,
  egg,
  thermometer,
  arrowLeftRight,
  search,
  sheet,
  check,
  volume2,
  logOut,
  helpCircle,
}

class AppLucideIcon extends StatelessWidget {
  final LucideGlyph glyph;
  final double size;
  final Color color;
  final double strokeWidth;

  const AppLucideIcon(
    this.glyph, {
    super.key,
    this.size = 20,
    this.color = const Color(0xFF2B1607),
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LucidePainter(
          glyph: glyph,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _LucidePainter extends CustomPainter {
  final LucideGlyph glyph;
  final Color color;
  final double strokeWidth;

  _LucidePainter({
    required this.glyph,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p = Path();
    switch (glyph) {
      case LucideGlyph.home:
        p.moveTo(3, 10);
        p.lineTo(12, 3);
        p.lineTo(21, 10);
        p.lineTo(21, 20);
        p.quadraticBezierTo(21, 21, 20, 21);
        p.lineTo(4, 21);
        p.quadraticBezierTo(3, 21, 3, 20);
        p.close();
        p.moveTo(9, 21);
        p.lineTo(9, 12);
        p.lineTo(15, 12);
        p.lineTo(15, 21);
        break;
      case LucideGlyph.clipboardList:
        p.addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 4, 16, 17), const Radius.circular(2)));
        p.addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 2, 8, 4), const Radius.circular(1)));
        p.moveTo(8, 11);
        p.lineTo(16, 11);
        p.moveTo(8, 15);
        p.lineTo(13, 15);
        break;
      case LucideGlyph.scale:
        p.moveTo(12, 3);
        p.lineTo(12, 20);
        p.moveTo(5, 7);
        p.lineTo(19, 7);
        p.moveTo(3, 14);
        p.lineTo(5, 7);
        p.lineTo(7, 14);
        p.quadraticBezierTo(5, 17, 3, 14);
        p.moveTo(17, 14);
        p.lineTo(19, 7);
        p.lineTo(21, 14);
        p.quadraticBezierTo(19, 17, 17, 14);
        p.moveTo(8, 20);
        p.lineTo(16, 20);
        break;
      case LucideGlyph.bellRing:
        p.moveTo(18, 8);
        p.cubicTo(18, 4.7, 15.3, 2, 12, 2);
        p.cubicTo(8.7, 2, 6, 4.7, 6, 8);
        p.cubicTo(6, 15, 3, 17, 3, 17);
        p.lineTo(21, 17);
        p.cubicTo(21, 17, 18, 15, 18, 8);
        p.moveTo(10.3, 21);
        p.quadraticBezierTo(12, 22.5, 13.7, 21);
        break;
      case LucideGlyph.user:
        p.addOval(const Rect.fromLTWH(8, 3, 8, 8));
        p.moveTo(5, 21);
        p.cubicTo(5, 17, 8, 15, 12, 15);
        p.cubicTo(16, 15, 19, 17, 19, 21);
        break;
      case LucideGlyph.egg:
        p.moveTo(12, 2);
        p.cubicTo(8, 2, 5, 10, 5, 14.5);
        p.cubicTo(5, 18.8, 8.1, 22, 12, 22);
        p.cubicTo(15.9, 22, 19, 18.8, 19, 14.5);
        p.cubicTo(19, 10, 16, 2, 12, 2);
        break;
      case LucideGlyph.thermometer:
        p.moveTo(14, 14.76);
        p.lineTo(14, 4);
        p.cubicTo(14, 2.9, 13.1, 2, 12, 2);
        p.cubicTo(10.9, 2, 10, 2.9, 10, 4);
        p.lineTo(10, 14.76);
        p.cubicTo(8.8, 15.5, 8, 16.9, 8, 18.5);
        p.cubicTo(8, 20.4, 9.8, 22, 12, 22);
        p.cubicTo(14.2, 22, 16, 20.4, 16, 18.5);
        p.cubicTo(16, 16.9, 15.2, 15.5, 14, 14.76);
        break;
      case LucideGlyph.arrowLeftRight:
        p.moveTo(8, 3);
        p.lineTo(4, 7);
        p.lineTo(8, 11);
        p.moveTo(4, 7);
        p.lineTo(20, 7);
        p.moveTo(16, 21);
        p.lineTo(20, 17);
        p.lineTo(16, 13);
        p.moveTo(20, 17);
        p.lineTo(4, 17);
        break;
      case LucideGlyph.search:
        p.addOval(const Rect.fromLTWH(3, 3, 15, 15));
        p.moveTo(21, 21);
        p.lineTo(16.65, 16.65);
        break;
      case LucideGlyph.sheet:
        p.addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 3, 18, 18), const Radius.circular(2)));
        p.moveTo(3, 9);
        p.lineTo(21, 9);
        p.moveTo(3, 15);
        p.lineTo(21, 15);
        p.moveTo(9, 9);
        p.lineTo(9, 21);
        break;
      case LucideGlyph.check:
        p.moveTo(20, 6);
        p.lineTo(9, 17);
        p.lineTo(4, 12);
        break;
      case LucideGlyph.volume2:
        p.moveTo(11, 5);
        p.lineTo(6, 9);
        p.lineTo(2, 9);
        p.lineTo(2, 15);
        p.lineTo(6, 15);
        p.lineTo(11, 19);
        p.close();
        p.moveTo(15.5, 8.5);
        p.quadraticBezierTo(17.5, 12, 15.5, 15.5);
        p.moveTo(18.5, 6);
        p.quadraticBezierTo(21.5, 12, 18.5, 18);
        break;
      case LucideGlyph.logOut:
        p.moveTo(9, 21);
        p.lineTo(5, 21);
        p.quadraticBezierTo(4, 21, 4, 20);
        p.lineTo(4, 4);
        p.quadraticBezierTo(4, 3, 5, 3);
        p.lineTo(9, 3);
        p.moveTo(16, 17);
        p.lineTo(21, 12);
        p.lineTo(16, 7);
        p.moveTo(21, 12);
        p.lineTo(9, 12);
        break;
      case LucideGlyph.helpCircle:
        p.addOval(const Rect.fromLTWH(2, 2, 20, 20));
        p.moveTo(9.1, 9);
        p.cubicTo(9.6, 7.5, 11.1, 6.8, 12.6, 7.2);
        p.cubicTo(14.1, 7.6, 15, 9, 14.5, 10.5);
        p.cubicTo(14.1, 11.7, 12, 12, 12, 14);
        p.moveTo(12, 17);
        p.lineTo(12.01, 17);
        break;
    }

    canvas.drawPath(p, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LucidePainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
