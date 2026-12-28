import 'package:flutter/material.dart';

class FadeSlideAnimation extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final double offset;

  const FadeSlideAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(
      milliseconds: 350,
    ),
    this.offset = 12,
  });

  @override
  Widget build(BuildContext context) {
    // Menghormati pengaturan aksesibilitas perangkat.
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    // Animasi saat widget pertama kali ditampilkan.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(
              0,
              offset * (1 - value),
            ),
            child: child,
          ),
        );
      },
    );
  }
}