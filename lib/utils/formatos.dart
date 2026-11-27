import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final _monedaFmt = NumberFormat('#,##0.00', 'en_US');

const List<String> _nombresMes = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

String formatoMoneda(double valor) {
  return '\$${_monedaFmt.format(valor)}';
}

String formatoFecha(String iso) {
  final dt = DateTime.tryParse(iso);
  if (dt == null) return iso;
  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  return '$d/$m/${dt.year}';
}

String claveMes(DateTime fecha) {
  final m = fecha.month.toString().padLeft(2, '0');
  return '${fecha.year}-$m';
}

String nombreMesAnio(DateTime fecha) {
  return '${_nombresMes[fecha.month - 1]} ${fecha.year}';
}

const List<String> categoriasGasto = [
  'Comida',
  'Transporte',
  'Servicios',
  'Ocio',
  'Salud',
  'Ahorro',
  'Otros',
];

const List<String> categoriasIngreso = [
  'Salario',
  'Freelance',
  'Ventas',
  'Regalo',
  'Otros',
];

IconData iconoCategoria(String categoria) {
  switch (categoria) {
    case 'Comida':
      return Icons.restaurant_rounded;
    case 'Transporte':
      return Icons.directions_car_rounded;
    case 'Servicios':
      return Icons.bolt_rounded;
    case 'Ocio':
      return Icons.sports_esports_rounded;
    case 'Salud':
      return Icons.favorite_rounded;
    case 'Ahorro':
      return Icons.savings_rounded;
    case 'Salario':
      return Icons.work_rounded;
    case 'Freelance':
      return Icons.laptop_mac_rounded;
    case 'Ventas':
      return Icons.storefront_rounded;
    case 'Regalo':
      return Icons.card_giftcard_rounded;
    default:
      return Icons.category_rounded;
  }
}

Color colorCategoria(String categoria) {
  switch (categoria) {
    case 'Comida':
      return const Color(0xFF38BDF8);
    case 'Transporte':
      return const Color(0xFF818CF8);
    case 'Servicios':
      return const Color(0xFFF59E0B);
    case 'Ocio':
      return const Color(0xFFE879F9);
    case 'Salud':
      return const Color(0xFFFB7185);
    case 'Ahorro':
      return const Color(0xFF34D399);
    case 'Salario':
      return const Color(0xFF2DD4BF);
    case 'Freelance':
      return const Color(0xFF60A5FA);
    default:
      return const Color(0xFF94A3B8);
  }
}

const Map<String, IconData> iconosMeta = {
  'viaje': Icons.flight_takeoff_rounded,
  'auto': Icons.directions_car_filled_rounded,
  'tech': Icons.devices_rounded,
  'casa': Icons.home_rounded,
  'estudio': Icons.school_rounded,
  'fondo': Icons.shield_rounded,
};