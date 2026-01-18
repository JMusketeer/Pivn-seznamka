import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A customizable animated wave widget that can be used as a background decoration.
/// The wave animates vertically (up/down) and horizontally (side-to-side) during
/// screen transitions.
class AnimatedWave extends StatefulWidget {
  /// The height of the wave section (how much of the screen it covers)
  final double height;

  /// The wave amplitude (how tall the wave peaks are)
  final double amplitude;

  /// Duration of the animation
  final Duration duration;

  /// Whether the wave should animate
  final bool animate;

  /// Callback when animation completes
  final VoidCallback? onAnimationComplete;

  /// The starting vertical offset (0.0 = bottom of container, 1.0 = top)
  final double startOffset;

  /// The ending vertical offset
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
  State<AnimatedWave> createState() => _AnimatedWaveState();
}

class _AnimatedWaveState extends State<AnimatedWave>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _verticalAnimation;
  late Animation<double> _horizontalAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _setupAnimations();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete?.call();
      }
    });

    if (widget.animate) {
      _controller.forward();
    }
  }

  void _setupAnimations() {
    _verticalAnimation = Tween<double>(
      begin: widget.startOffset,
      end: widget.endOffset,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Horizontal wave motion - creates the sideways wave effect
    _horizontalAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(AnimatedWave oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate) {
      _controller.forward(from: 0.0);
    } else if (!widget.animate && oldWidget.animate) {
      _controller.stop();
    }

    if (widget.startOffset != oldWidget.startOffset ||
        widget.endOffset != oldWidget.endOffset) {
      _setupAnimations();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: WavePainter(
            verticalOffset: _verticalAnimation.value,
            horizontalPhase: _horizontalAnimation.value,
            amplitude: widget.amplitude,
          ),
        );
      },
    );
  }
}

/// Custom painter that draws the wave with gradient
class WavePainter extends CustomPainter {
  final double verticalOffset;
  final double horizontalPhase;
  final double amplitude;

  WavePainter({
    required this.verticalOffset,
    required this.horizontalPhase,
    required this.amplitude,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFF5A623).withAlpha((0.9 * 255).toInt()),
          const Color(0xFFF5841F).withAlpha((0.95 * 255).toInt()),
          const Color(0xFFE86F1A),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Calculate the vertical position based on offset
    // 0.0 = wave at bottom, 1.0 = wave covers more screen
    final baseY = size.height * (1.0 - verticalOffset * 0.5);

    // Start from bottom left
    path.moveTo(0, size.height);

    // Draw to the starting point of the wave
    path.lineTo(0, baseY);

    // Draw the wave using bezier curves
    // The horizontal phase shifts the wave sideways during animation
    final phaseShift = horizontalPhase * size.width * 0.3;

    for (double x = 0; x <= size.width; x += 1) {
      // Create a smooth wave using sine function
      // The phase shift creates the horizontal movement effect
      final normalizedX = (x + phaseShift) / size.width;
      final waveY = baseY + math.sin(normalizedX * 2 * math.pi) * amplitude;
      path.lineTo(x, waveY);
    }

    // Complete the path to bottom right and back to start
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.verticalOffset != verticalOffset ||
        oldDelegate.horizontalPhase != horizontalPhase ||
        oldDelegate.amplitude != amplitude;
  }
}

/// A static wave widget for use when animation is not needed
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
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: WavePainter(
        verticalOffset: verticalOffset,
        horizontalPhase: 0.0,
        amplitude: amplitude,
      ),
    );
  }
}
