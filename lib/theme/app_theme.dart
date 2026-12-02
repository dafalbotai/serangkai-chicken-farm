import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Token visual "Warm Heritage Poultry & Hatchery" (Material You / M3).
class AppColors {
  static const Color surface = Color(0xFFFFF8F5);
  static const Color surfaceLow = Color(0xFFFFF1EA);
  static const Color surfaceContainer = Color(0xFFFFEADE);
  static const Color surfaceHigh = Color(0xFFFFE3D2);
  static const Color surfaceHighest = Color(0xFFFFDCC6);

  static const Color primary = Color(0xFF8D4B00);
  static const Color primaryAmber = Color(0xFFD97706);
  static const Color primaryGoldTop = Color(0xFFFCE38A);
  static const Color secondary = Color(0xFFAC3400);
  static const Color tertiary = Color(0xFF186A22);
  static const Color tertiaryContainer = Color(0xFFA3F69C);
  static const Color tertiarySoft = Color(0xFFE8F5E9);

  static const Color ink = Color(0xFF2B1607);
  static const Color muted = Color(0xFF554336);
  static const Color outline = Color(0xFFDBC2B0);
  static const Color danger = Color(0xFFBA1A1A);
  static const Color dangerContainer = Color(0xFFFFDBD0);

  static const LinearGradient appBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFBF7),
      Color(0xFFFFF3EB),
      Color(0xFFFFE7D6),
    ],
  );

  static const LinearGradient heroAmberGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGoldTop, primaryAmber],
  );

  static const LinearGradient heroTerracottaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryAmber, secondary],
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    surface: AppColors.surface,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    tertiary: AppColors.tertiary,
    error: AppColors.danger,
  );

  const fallbackFonts = ['Roboto', 'sans-serif'];

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackFonts,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackFonts,
        color: AppColors.ink,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackFonts,
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackFonts,
        color: AppColors.ink,
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackFonts,
        color: AppColors.muted,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackFonts,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.1,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primaryAmber, width: 2),
      ),
    ),
  );
}

class WarmGradientScaffoldBg extends StatelessWidget {
  final Widget child;
  const WarmGradientScaffoldBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.appBackgroundGradient),
      child: child,
    );
  }
}

class SquigglyWaveProgress extends StatelessWidget {
  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double height;

  const SquigglyWaveProgress({
    super.key,
    required this.progress,
    this.activeColor = AppColors.ink,
    this.trackColor = const Color(0x442B1607),
    this.height = 18,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _SquigglyPainter(
              progress: value,
              activeColor: activeColor,
              trackColor: trackColor,
            ),
          ),
        );
      },
    );
  }
}

class _SquigglyPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _SquigglyPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final activeEndX = size.width * progress;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(activeEndX, midY), Offset(size.width, midY), trackPaint);

    if (activeEndX > 2) {
      final wavePaint = Paint()
        ..color = activeColor
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final path = Path();
      const wavelength = 18.0;
      const amplitude = 4.2;
      path.moveTo(0, midY);
      for (double x = 0; x <= activeEndX; x += 2) {
        final y = midY + math.sin((x / wavelength) * 2 * math.pi) * amplitude;
        path.lineTo(x, y);
      }
      canvas.drawPath(path, wavePaint);

      final dotPaint = Paint()..color = activeColor;
      final endY = midY + math.sin((activeEndX / wavelength) * 2 * math.pi) * amplitude;
      canvas.drawCircle(Offset(activeEndX, endY), 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SquigglyPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}
