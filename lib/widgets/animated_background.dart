import 'package:flutter/material.dart';

class AnimatedBackground extends StatelessWidget {
  final List<Color> gradientColors;
  final Color blob1Color;
  final Color blob2Color;
  final Widget child;

  const AnimatedBackground({
    super.key,
    required this.gradientColors,
    required this.blob1Color,
    required this.blob2Color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Blob haut droite
          Positioned(
            top: -60,
            right: -60,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 900),
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: blob1Color,
              ),
            ),
          ),
          // Blob bas gauche
          Positioned(
            bottom: 80,
            left: -80,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 900),
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: blob2Color,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}