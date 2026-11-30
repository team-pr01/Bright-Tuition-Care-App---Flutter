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
  late final AnimationController _loopController;

  late final Animation<double> _shapeProgress;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _sheenSweep;

  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);

    _shapeProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOutCubic),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.08, 0.45, curve: Curves.easeInOut),
    );

    // Slow, silky zoom-in: 0.22 -> 1.05 -> 1.0
    _logoScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.22, end: 1.05)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 70,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutSine)),
        weight: 30,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.08, 0.88),
      ),
    );

    _sheenSweep = CurvedAnimation(
      parent: _loopController,
      curve: const Interval(0.15, 0.85, curve: Curves.easeInOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) _introController.forward();
      });
    });

    _holdTimer = Timer(const Duration(seconds: 20), () {
      if (!mounted) return;
      widget.onFinish?.call();
    });
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _introController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary01;
    final deepEdge =
        Color.lerp(primary, const Color(0xFF061626), 0.20) ?? primary;

    return Scaffold(
      backgroundColor: primary,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.15,
            colors: [
              primary,
              deepEdge,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            /// ================= MINIMAL GEOMETRIC SHAPES =================
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([_introController, _loopController]),
                builder: (context, _) {
                  return CustomPaint(
                    painter: _MinimalShapePainter(
                      introProgress: _shapeProgress.value,
                      ambientProgress: _loopController.value,
                    ),
                  );
                },
              ),
            ),

            /// ================= SLOW ZOOM-IN + SHEEN LOGO =================
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: AnimatedBuilder(
                  animation: _sheenSweep,
                  builder: (context, child) {
                    final sweep = -0.8 + (_sheenSweep.value * 2.6);
                    return ShaderMask(
                      blendMode: BlendMode.srcATop,
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          begin: Alignment(sweep - 0.35, -0.4),
                          end: Alignment(sweep + 0.35, 0.4),
                          colors: [
                            Colors.white.withOpacity(0.82),
                            Colors.white,
                            Colors.white.withOpacity(0.82),
                          ],
                          stops: const [0.35, 0.50, 0.65],
                        ).createShader(bounds);
                      },
                      child: child,
                    );
                  },
                  child: Image.asset(
                    'assets/images/logo-white-vertical.png',
                    width: 185,
                  ),
                ),
              ),
            ),

            /// ================= MINIMAL BOTTOM PROGRESS BAR =================
            Positioned(
              bottom: 48,
              child: FadeTransition(
                opacity: _logoFade,
                child: Container(
                  width: 88,
                  height: 2.5,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: AnimatedBuilder(
                    animation: _loopController,
                    builder: (context, _) {
                      return Align(
                        alignment: Alignment(
                          -1.5 + (_loopController.value * 3.0),
                          0,
                        ),
                        child: Container(
                          width: 32,
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MinimalShapePainter extends CustomPainter {
  final double introProgress;
  final double ambientProgress;

  _MinimalShapePainter({
    required this.introProgress,
    required this.ambientProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final drift = (ambientProgress - 0.5) * 10;
    final slideOffset = (1.0 - introProgress) * 50;

    // 1. Top-Right Minimal Angled Rounded Shapes (Layered Pair)
    canvas.save();
    canvas.translate(
      size.width * 0.92 + slideOffset,
      size.height * 0.08 - slideOffset + drift,
    );
    canvas.rotate(-math.pi / 5);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 250, height: 250),
        const Radius.circular(48),
      ),
      Paint()..color = Colors.white.withOpacity(0.05 * introProgress),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(18, -18), width: 180, height: 180),
        const Radius.circular(38),
      ),
      Paint()..color = Colors.white.withOpacity(0.09 * introProgress),
    );
    canvas.restore();

    // 2. Bottom-Left Minimal Angled Rounded Shapes (Layered Pair)
    canvas.save();
    canvas.translate(
      size.width * 0.08 - slideOffset,
      size.height * 0.92 + slideOffset - drift,
    );
    canvas.rotate(-math.pi / 5);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 260, height: 260),
        const Radius.circular(48),
      ),
      Paint()..color = Colors.white.withOpacity(0.05 * introProgress),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(-18, 18), width: 185, height: 185),
        const Radius.circular(38),
      ),
      Paint()..color = Colors.white.withOpacity(0.09 * introProgress),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MinimalShapePainter oldDelegate) {
    return oldDelegate.introProgress != introProgress ||
        oldDelegate.ambientProgress != ambientProgress;
  }
}