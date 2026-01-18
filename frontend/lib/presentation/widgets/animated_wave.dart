import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A wave fill widget that animates its height to create a "filling glass" effect.
/// Uses TweenAnimationBuilder for smooth height transitions.
class WaveFill extends StatelessWidget {
  /// The fill level from 0.0 (empty) to 1.0 (full)
  final double fillLevel;

  /// Animation duration
  final Duration duration;

  /// Wave amplitude (height of wave peaks)
  final double amplitude;

  const WaveFill({
    super.key,
    required this.fillLevel,
    this.duration = const Duration(milliseconds: 800),
    this.amplitude = 25,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: fillLevel),
      duration: duration,
      curve: Curves.easeInOut,
      builder: (context, animatedFillLevel, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _WaveFillPainter(
            fillLevel: animatedFillLevel,
            amplitude: amplitude,
          ),
        );
      },
    );
  }
}

class _WaveFillPainter extends CustomPainter {
  final double fillLevel;
  final double amplitude;

  _WaveFillPainter({required this.fillLevel, required this.amplitude});

  @override
  void paint(Canvas canvas, Size size) {
    if (fillLevel <= 0) return;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFF5A623).withAlpha(230),
          const Color(0xFFF5841F).withAlpha(245),
          const Color(0xFFE86F1A),
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Calculate where the wave starts (from bottom, going up)
    final waveTop = size.height * (1.0 - fillLevel);

    // Start at bottom left
    path.moveTo(0, size.height);

    // Draw left edge up to wave start
    path.lineTo(0, waveTop + amplitude);

    // Draw wavy top edge
    for (double x = 0; x <= size.width; x += 2) {
      final normalizedX = x / size.width;
      // Multiple sine waves for more organic look
      final waveY =
          waveTop +
          math.sin(normalizedX * math.pi * 2) * amplitude * 0.6 +
          math.sin(normalizedX * math.pi * 4 + 1) * amplitude * 0.4;
      path.lineTo(x, waveY);
    }

    // Complete the path
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WaveFillPainter oldDelegate) {
    return oldDelegate.fillLevel != fillLevel ||
        oldDelegate.amplitude != amplitude;
  }
}

/// Legacy exports for compatibility
class AnimatedWave extends StatelessWidget {
  final double height;
  final double amplitude;
  final Duration duration;
  final bool animate;
  final VoidCallback? onAnimationComplete;
  final double startOffset;
  final double endOffset;

  const AnimatedWave({
    super.key,
    this.height = 300,
    this.amplitude = 40,
    this.duration = const Duration(milliseconds: 800),
    this.animate = false,
    this.onAnimationComplete,
    this.startOffset = 0.0,
    this.endOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _WaveFillPainter(fillLevel: 1.0, amplitude: amplitude),
      ),
    );
  }
}

class StaticWave extends StatelessWidget {
  final double height;
  final double amplitude;
  final double verticalOffset;

  const StaticWave({
    super.key,
    this.height = 300,
    this.amplitude = 40,
    this.verticalOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _WaveFillPainter(fillLevel: 1.0, amplitude: amplitude),
      ),
    );
  }
}
