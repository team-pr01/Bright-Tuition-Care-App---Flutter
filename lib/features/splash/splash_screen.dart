import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:btcclient/core/config/theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback? onFinish;

  const SplashScreen({
    super.key,
    this.onFinish,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _ambientController;

  late final Animation<double> _backdropAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _breathingAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _lineAnimation;

  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);

    _breathingAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _ambientController,
        curve: Curves.easeInOut,
      ),
    );

    _backdropAnimation = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.15, 0.70, curve: Curves.easeOut),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.76, end: 1.05)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 65,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.15, 0.92),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.15, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    _lineAnimation = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOutExpo),
    );

    _introController.forward();

    _holdTimer = Timer(const Duration(seconds: 20), () {
      if (!mounted) return;
      widget.onFinish?.call();
    });
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _introController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 👈 Using your primary colors
    final primary = AppColors.primary01;
    final deeperPrimary = Color.lerp(primary, Colors.black, 0.3) ?? primary;
    final brighterPrimary = Color.lerp(primary, Colors.white, 0.15) ?? primary;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              brighterPrimary, // 👈 Light primary
              primary,         // 👈 Main primary (0D99FF)
              deeperPrimary,   // 👈 Darker primary
            ],
            stops: const [0.0, 0.52, 1.0],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            /// ================= GEOMETRIC BACKDROP =================
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _backdropAnimation,
                  _ambientController,
                ]),
                builder: (context, _) {
                  return CustomPaint(
                    painter: _GeometricBackdropPainter(
                      introProgress: _backdropAnimation.value,
                      ambientProgress: _ambientController.value,
                    ),
                  );
                },
              ),
            ),

            /// ================= CENTER LOGO & ACCENT =================
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: ScaleTransition(
                        scale: _breathingAnimation,
                        // 👈 If your logo is white, keep it. 
                        // If it's dark, use the white version of your logo here.
                        child: Image.asset(
                          'assets/images/logo-white-vertical.png',
                          width: 180,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedBuilder(
                  animation: _lineAnimation,
                  builder: (context, _) {
                    return Opacity(
                      opacity: _fadeAnimation.value * 0.85,
                      child: Container(
                        width: 48 * _lineAnimation.value,
                        height: 3,
                        decoration: BoxDecoration(
                          // 👈 Accent line using your light primary color
                          color: AppColors.primary02, 
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GeometricBackdropPainter extends CustomPainter {
  final double introProgress;
  final double ambientProgress;

  _GeometricBackdropPainter({
    required this.introProgress,
    required this.ambientProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final drift = (ambientProgress - 0.5) * 14;
    final introOffset = (1.0 - introProgress) * 40;

    // 👈 Using AppColors.primary02 (Light Primary) for shapes 
    // with very low opacity so they act as a watermark.
    final shapeColor = AppColors.primary02;

    // 1. Sweeping Top Diagonal Architectural Plane
    final topPlane = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.24 - introOffset + drift * 0.5)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.34 - introOffset,
        0,
        size.height * 0.14 - introOffset - drift * 0.4,
      )
      ..close();

    canvas.drawPath(
      topPlane,
      Paint()..color = shapeColor.withOpacity(0.05 * introProgress),
    );

    // 2. Sweeping Bottom Diagonal Ribbon
    final bottomRibbon = Path()
      ..moveTo(0, size.height * 0.78 + introOffset - drift * 0.4)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.68 + introOffset,
        size.width,
        size.height * 0.84 + introOffset + drift * 0.5,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      bottomRibbon,
      Paint()..color = shapeColor.withOpacity(0.06 * introProgress),
    );

    // 3. Secondary Bottom Accent Facet
    final bottomFacet = Path()
      ..moveTo(0, size.height * 0.88 + introOffset + drift * 0.3)
      ..lineTo(size.width * 0.78, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      bottomFacet,
      Paint()..color = shapeColor.withOpacity(0.05 * introProgress),
    );

    // 4. Center Rotated Rounded Diamond Frame
    final center = Offset(size.width / 2, size.height / 2);
    final frameSize = size.width * (0.62 + 0.06 * introProgress);
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: frameSize, height: frameSize),
      const Radius.circular(38),
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(
      (math.pi / 4) + (1.0 - introProgress) * 0.12 + (ambientProgress * 0.04),
    );

    canvas.drawRRect(
      frameRect,
      Paint()..color = shapeColor.withOpacity(0.04 * introProgress),
    );

    canvas.drawRRect(
      frameRect,
      Paint()
        ..color = shapeColor.withOpacity(0.11 * introProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    // 5. Top-Right Floating Rotated Rounded Square Accent
    canvas.save();
    canvas.translate(
      size.width * 0.86,
      size.height * 0.16 + drift * 0.8 - introOffset,
    );
    canvas.rotate(math.pi / 6 + ambientProgress * 0.08);
    final topAccent = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 110, height: 110),
      const Radius.circular(24),
    );
    canvas.drawRRect(
      topAccent,
      Paint()..color = shapeColor.withOpacity(0.05 * introProgress),
    );
    canvas.restore();

    // 6. Bottom-Left Floating Rotated Rounded Square Accent
    canvas.save();
    canvas.translate(
      size.width * 0.14,
      size.height * 0.82 - drift * 0.8 + introOffset,
    );
    canvas.rotate(-math.pi / 7 - ambientProgress * 0.06);
    final bottomAccent = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 96, height: 96),
      const Radius.circular(22),
    );
    canvas.drawRRect(
      bottomAccent,
      Paint()
        ..color = shapeColor.withOpacity(0.08 * introProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GeometricBackdropPainter oldDelegate) {
    return oldDelegate.introProgress != introProgress ||
        oldDelegate.ambientProgress != ambientProgress;
  }
}