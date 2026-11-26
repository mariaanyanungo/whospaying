import 'package:flutter/material.dart';

class FadeSlide extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final double offset;

  const FadeSlide({
    super.key,
    required this.child,
    required this.animation,
    this.offset = 30.0,
  });

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: disableAnimations ? 1.0 : animation.value,
          child: Transform.translate(
            offset: Offset(0, disableAnimations ? 0 : (1 - animation.value) * offset),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
