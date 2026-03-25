// lib/widgets/mascot.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

enum MascotMood { welcome, worried, celebrate }

class Mascot extends StatelessWidget {
  final MascotMood mood;
  final bool showConfetti;
  final double size;

  const Mascot({
    super.key,
    required this.mood,
    this.showConfetti = false,
    this.size = 160,
  });

  String get _asset {
    switch (mood) {
      case MascotMood.welcome:
        return 'assets/mascot/wave.png';
      case MascotMood.worried:
        return 'assets/mascot/worried.png';
      case MascotMood.celebrate:
        return 'assets/mascot/jump.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pose = ClipOval(
      child: Image.asset(
        _asset,
        key: ValueKey(_asset),
        width: size * 0.82,
        height: size * 0.82,
        fit: BoxFit.cover,
      ),
    );

    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withOpacity(0.40),
            AppTheme.accent.withOpacity(0.30),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            // tinted shadow (no “screen dim” feel)
            color: AppTheme.primary.withOpacity(0.16),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) {
          return FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(anim),
              child: child,
            ),
          );
        },
        child: pose,
      ),
    );

    Widget animated;
    if (mood == MascotMood.celebrate) {
      // Slower, visible “jump”
      animated = badge
          .animate()
          .moveY(
            begin: 0,
            end: -18,
            duration: 260.ms,
            curve: Curves.easeOutCubic,
          )
          .then(delay: 140.ms)
          .moveY(
            begin: -18,
            end: 0,
            duration: 420.ms,
            curve: Curves.bounceOut,
          )
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.06, 1.06),
            duration: 140.ms,
            curve: Curves.easeOut,
          )
          .then()
          .scale(
            begin: const Offset(1.06, 1.06),
            end: const Offset(1, 1),
            duration: 200.ms,
            curve: Curves.easeInOut,
          );
    } else {
      // Better idle: breathing + sway + tiny tilt
      animated = badge
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: -6, duration: 1200.ms, curve: Curves.easeInOut)
          .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.02, 1.02),
              duration: 1200.ms,
              curve: Curves.easeInOut)
          .rotate(
              begin: -0.012,
              end: 0.012,
              duration: 1200.ms,
              curve: Curves.easeInOut);
    }

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        animated,
        if (showConfetti)
          const Positioned.fill(
            child: IgnorePointer(
              child: _ConfettiBurst(anchorX: 0.55, anchorY: 0.45),
            ),
          ),
        if (mood == MascotMood.celebrate)
          const Positioned.fill(
            child: IgnorePointer(
              child: _SparklesOverlay(),
            ),
          ),
      ],
    );
  }
}

class SpeechBubble extends StatelessWidget {
  final String text;
  final double maxWidth;

  const SpeechBubble({
    super.key,
    required this.text,
    this.maxWidth = 220,
  });

  @override
  Widget build(BuildContext context) {
    // Warmer, less harsh than pure white
    final bubbleColor = AppTheme.cardWhite.withOpacity(0.78);
    final borderColor = AppTheme.primary.withOpacity(0.28);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textDark,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),

          // Tail = triangle painter (no rotated-square black artifact)
          Positioned(
            bottom: -8,
            left: 22,
            child: CustomPaint(
              size: const Size(18, 12),
              painter: _BubbleTailPainter(
                fill: bubbleColor,
                stroke: borderColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final Color fill;
  final Color stroke;

  _BubbleTailPainter({required this.fill, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(6, size.height)
      ..close();

    final fillPaint = Paint()
      ..color = fill
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) {
    return oldDelegate.fill != fill || oldDelegate.stroke != stroke;
  }
}

class _SparklesOverlay extends StatelessWidget {
  const _SparklesOverlay();

  @override
  Widget build(BuildContext context) {
    Widget star(double top, double left, double size) {
      return Positioned(
        top: top,
        left: left,
        child: Icon(
          Icons.auto_awesome,
          size: size,
          color: AppTheme.secondary.withOpacity(0.9),
        )
            .animate(onPlay: (c) => c.repeat())
            .fadeIn(duration: 250.ms)
            .then(delay: 200.ms)
            .fadeOut(duration: 350.ms), // comma (NOT semicolon)
      );
    }

    return Stack(
      children: [
        star(10, 20, 18),
        star(25, 120, 16),
        star(105, 10, 14),
        star(120, 135, 18),
      ],
    );
  }
}

/// Lightweight confetti
class _ConfettiBurst extends StatefulWidget {
  final double anchorX;
  final double anchorY;
  const _ConfettiBurst({required this.anchorX, required this.anchorY});

  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ConfettiPainter(
        progress: _c,
        anchorX: widget.anchorX,
        anchorY: widget.anchorY,
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final Animation<double> progress;
  final double anchorX;
  final double anchorY;

  _ConfettiPainter({
    required this.progress,
    required this.anchorX,
    required this.anchorY,
  }) : super(repaint: progress);

  final _rng = Random(7);
  static const _colors = [
    AppTheme.primary,
    AppTheme.secondary,
    AppTheme.accent,
    AppTheme.coral,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOut.transform(progress.value);
    final center = Offset(size.width * anchorX, size.height * anchorY);

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 80; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final dist = (30 + _rng.nextDouble() * 110) * t;
      final dx = cos(angle) * dist;
      final dy = sin(angle) * dist + (t * t * 70);

      final w = 3 + _rng.nextDouble() * 5;
      final h = 2 + _rng.nextDouble() * 7;

      paint.color =
          _colors[i % _colors.length].withOpacity((1 - t).clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(center.dx + dx, center.dy + dy);
      canvas.rotate(angle + t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}