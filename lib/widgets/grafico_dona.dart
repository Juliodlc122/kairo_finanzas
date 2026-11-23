import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/formatos.dart';

class GraficoDona extends StatelessWidget {
  final Map<String, double> datos;

  const GraficoDona({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    final total = datos.values.fold<double>(0, (sum, val) => sum + val);

    return SizedBox(
      width: 145,
      height: 145,
      child: CustomPaint(
        painter: _DonaPainter(datos: datos, total: total),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Gastos',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                formatoMoneda(total),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonaPainter extends CustomPainter {
  final Map<String, double> datos;
  final double total;

  _DonaPainter({required this.datos, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = (size.width / 2) - 12;
    final rect = Rect.fromCircle(center: centro, radius: radio);

    final fondoPaint = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;

    canvas.drawCircle(centro, radio, fondoPaint);

    if (total <= 0 || datos.isEmpty) return;

    double anguloInicio = -pi / 2;
    final espacio = datos.length > 1 ? 0.06 : 0.0;

    datos.forEach((categoria, valor) {
      final barrido = (valor / total) * (2 * pi) - espacio;
      if (barrido > 0) {
        final paint = Paint()
          ..color = colorCategoria(categoria)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round;

        canvas.drawArc(rect, anguloInicio, barrido, false, paint);
        anguloInicio += barrido + espacio;
      }
    });
  }

  @override
  bool shouldRepaint(covariant _DonaPainter oldDelegate) {
    return oldDelegate.total != total || oldDelegate.datos != datos;
  }
}