import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/movimiento.dart';
import '../utils/formatos.dart';
import '../widgets/glass_card.dart';
import '../widgets/grafico_dona.dart';
import '../widgets/modal_movimiento.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _balance = 0;
  double _ingresos = 0;
  double _gastos = 0;
  Map<String, double> _porCategoria = {};
  List<Movimiento> _recientes = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
    DatabaseHelper.instance.cambios.addListener(_cargarDatos);
  }

  @override
  void dispose() {
    DatabaseHelper.instance.cambios.removeListener(_cargarDatos);
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    final resumen = await DatabaseHelper.instance.obtenerResumen();
    final categorias = await DatabaseHelper.instance.obtenerGastosPorCategoria();
    final recientes = await DatabaseHelper.instance.obtenerMovimientos(limite: 5);

    if (!mounted) return;
    setState(() {
      _balance = resumen['balance'] ?? 0;
      _ingresos = resumen['ingresos'] ?? 0;
      _gastos = resumen['gastos'] ?? 0;
      _porCategoria = categorias;
      _recientes = recientes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 115),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kairo',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Resumen financiero',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => mostrarModalMovimiento(context),
                child: const GlassCard(
                  padding: EdgeInsets.all(11),
                  borderRadius: 16,
                  child: Icon(Icons.add_rounded, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // tarjeta principal de balance
          GlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 28,
            tint: const Color(0xFF38BDF8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Balance disponible',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  formatoMoneda(_balance),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _MiniDato(
                        titulo: 'Ingresos',
                        monto: formatoMoneda(_ingresos),
                        icono: Icons.arrow_downward_rounded,
                        color: const Color(0xFF34D399),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniDato(
                        titulo: 'Gastos',
                        monto: formatoMoneda(_gastos),
                        icono: Icons.arrow_upward_rounded,
                        color: const Color(0xFFFB7185),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // grafico de gastos por categoria
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                GraficoDona(datos: _porCategoria),
                const SizedBox(width: 18),
                Expanded(
                  child: _porCategoria.isEmpty
                      ? const Text(
                          'Registra gastos para ver tu distribucion por categoria.',
                          style: TextStyle(color: Colors.white60, fontSize: 13),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _porCategoria.entries.take(4).map((e) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: colorCategoria(e.key),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      e.key,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    formatoMoneda(e.value),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          const Text(
            'Movimientos recientes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          if (_recientes.isEmpty)
            const GlassCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Aun no hay movimientos registrados',
                    style: TextStyle(color: Colors.white60),
                  ),
                ),
              ),
            )
          else
            ..._recientes.map((mov) {
              final esIngreso = mov.tipo == 'ingreso';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => mostrarModalMovimiento(context, editar: mov),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderRadius: 20,
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(
                              colorCategoria(mov.categoria).red,
                              colorCategoria(mov.categoria).green,
                              colorCategoria(mov.categoria).blue,
                              0.22,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            iconoCategoria(mov.categoria),
                            color: colorCategoria(mov.categoria),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mov.titulo,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '${mov.categoria} · ${formatoFecha(mov.fecha)}',
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${esIngreso ? '+' : '-'}${formatoMoneda(mov.monto)}',
                          style: TextStyle(
                            color: esIngreso
                                ? const Color(0xFF34D399)
                                : const Color(0xFFFB7185),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _MiniDato extends StatelessWidget {
  final String titulo;
  final String monto;
  final IconData icono;
  final Color color;

  const _MiniDato({
    required this.titulo,
    required this.monto,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x16FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x22FFFFFF)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Color.fromRGBO(color.red, color.green, color.blue, 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(icono, color: color, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
                Text(
                  monto,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}