import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class GirlAnimation extends StatelessWidget {
  final String animationState;
  const GirlAnimation({super.key, this.animationState = 'Girl_Waving_Looping'});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Lottie.network(
        'https://lottie.host/9a2b9a8e-7b1e-4b2e-8c3f-1a2b3c4d5e6f/animation.json',
        fit: BoxFit.contain,
        repeat: true,
        errorBuilder: (context, error, stack) {
          // Fallback to animated emoji-style placeholder
          return const _GirlPlaceholder();
        },
      ),
    );
  }
}

class _GirlPlaceholder extends StatefulWidget {
  const _GirlPlaceholder();

  @override
  State<_GirlPlaceholder> createState() => _GirlPlaceholderState();
}

class _GirlPlaceholderState extends State<_GirlPlaceholder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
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
      builder: (_, __) => Transform.rotate(
        angle: (_controller.value - 0.5) * 0.3,
        alignment: Alignment.bottomCenter,
        child: const Text('👧', style: TextStyle(fontSize: 80)),
      ),
    );
  }
}
