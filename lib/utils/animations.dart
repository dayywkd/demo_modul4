import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AppAnimations {
  // Standard fade in animation
  static List<Effect> fadeIn({Duration delay = Duration.zero}) => [
        FadeEffect(duration: 500.ms, delay: delay),
        SlideEffect(
            begin: const Offset(0, 0.1), duration: 500.ms, delay: delay),
      ];

  // Slide from left animation
  static List<Effect> slideInLeft({Duration delay = Duration.zero}) => [
        FadeEffect(duration: 600.ms, delay: delay),
        SlideEffect(
            begin: const Offset(-0.5, 0), duration: 600.ms, delay: delay),
      ];

  // Slide from right animation
  static List<Effect> slideInRight({Duration delay = Duration.zero}) => [
        FadeEffect(duration: 600.ms, delay: delay),
        SlideEffect(
            begin: const Offset(0.5, 0), duration: 600.ms, delay: delay),
      ];

  // Scale animation
  static List<Effect> scaleIn({Duration delay = Duration.zero}) => [
        FadeEffect(duration: 500.ms, delay: delay),
        ScaleEffect(
            begin: const Offset(0.8, 0.8), duration: 500.ms, delay: delay),
      ];

  // Bounce animation for buttons
  static List<Effect> bounce({Duration delay = Duration.zero}) => [
        FadeEffect(duration: 400.ms, delay: delay),
        ScaleEffect(
          begin: const Offset(0.9, 0.9),
          duration: 400.ms,
          delay: delay,
          curve: Curves.elasticOut,
        ),
      ];

  // Shake animation for errors
  static List<Effect> shake({Duration delay = Duration.zero}) => [
        ShakeEffect(
          hz: 4,
          duration: 500.ms,
          delay: delay,
          curve: Curves.elasticInOut,
        ),
      ];
}
