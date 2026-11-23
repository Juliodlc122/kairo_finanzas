import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color? tint;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 24,
    this.blur = 18,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = tint ?? Colors.white;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromRGBO(baseColor.red, baseColor.green, baseColor.blue, 0.16),
                Color.fromRGBO(baseColor.red, baseColor.green, baseColor.blue, 0.05),
              ],
            ),
            border: Border.all(
              color: const Color(0x38FFFFFF),
              width: 1.1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x28000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// fondo oscuro con luces para que resalte el efecto cristal
class LiquidBackground extends StatelessWidget {
  final Widget child;

  const LiquidBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF040915),
                Color(0xFF0A1630),
                Color(0xFF060E20),
              ],
            ),
          ),
        ),
        Positioned(
          top: -90,
          left: -70,
          child: _OrbeLuz(
            size: 280,
            color: const Color(0xFF1D4ED8),
            opacidad: 0.42,
          ),
        ),
        Positioned(
          top: 220,
          right: -100,
          child: _OrbeLuz(
            size: 260,
            color: const Color(0xFF0EA5E9),
            opacidad: 0.30,
          ),
        ),
        Positioned(
          bottom: -80,
          left: 40,
          child: _OrbeLuz(
            size: 240,
            color: const Color(0xFF4F46E5),
            opacidad: 0.32,
          ),
        ),
        child,
      ],
    );
  }
}

class _OrbeLuz extends StatelessWidget {
  final double size;
  final Color color;
  final double opacidad;

  const _OrbeLuz({
    required this.size,
    required this.color,
    required this.opacidad,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color.fromRGBO(color.red, color.green, color.blue, opacidad),
            Color.fromRGBO(color.red, color.green, color.blue, 0.0),
          ],
        ),
      ),
    );
  }
}