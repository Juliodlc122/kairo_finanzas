import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/movimiento.dart';
import '../utils/formatos.dart';
import '../widgets/confirmar_dialogo.dart';
import '../widgets/glass_card.dart';
import '../widgets/grafico_dona.dart';
import '../widgets/modal_movimiento.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  DateTime _mesActual = DateTime(DateTime.now().year, DateTime.now().month);
  double _balance = 0;
  double _balanceExtra = 0;
  double _ingresos = 0;
  double _gastos = 0;
  Map<String, double> _porCategoria = {};
  List<Movimiento> _recientes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cargarDatos();
    DatabaseHelper.instance.cambios.addListener(_cargarDatos);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DatabaseHelper.instance.cambios.removeListener(_cargarDatos);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final hoy = DateTime.now();
      if (hoy.year != _mesActual.year || hoy.month != _mesActual.month) {
        _mesActual = DateTime(hoy.year, hoy.month);
        DatabaseHelper.instance.irMesActual();
        _cargarDatos();
      }
    }
  }

  Future<void> _cargarDatos() async {
    final hoy = DateTime.now();
    _mesActual = DateTime(hoy.year, hoy.month);

    final mes = claveMes(_mesActual);
    final resumen = await DatabaseHelper.instance.obtenerResumen(mes: mes);
    final extra = await DatabaseHelper.instance.obtenerBalanceExtra(mes);
    final categorias =
        await DatabaseHelper.instance.obtenerGastosPorCategoria(mes: mes);
    final recientes = await DatabaseHelper.instance.obtenerMovimientos(
      mes: mes,
      limite: 8,
    );

    if (!mounted) return;
    setState(() {
      _balance = resumen['balance'] ?? 0;
      _balanceExtra = extra;
      _ingresos = resumen['ingresos'] ?? 0;
      _gastos = resumen['gastos'] ?? 0;
      _porCategoria = categorias;
      _recientes = recientes;
    });
  }

  Future<void> _eliminar(
    Movimiento mov, {
    bool pedirConfirmacion = true,
  }) async {
    if (mov.id == null) return;
    final messenger = ScaffoldMessenger.of(context);

    if (pedirConfirmacion) {
      final ok = await confirmarEliminacion(
        context,
        titulo: 'Eliminar movimiento',
        mensaje:
            '¿Seguro que deseas eliminar "${mov.titulo}" (${formatoMoneda(mov.monto)})?',
      );
      if (!ok) return;
    }

    if (mounted) {
      setState(() => _recientes.removeWhere((e) => e.id == mov.id));
    }
    await DatabaseHelper.instance.eliminarMovimiento(mov.id!);

    mostrarSnackDeshacer(
      messenger,
      mensaje: 'Eliminado: ${mov.titulo}',
      onDeshacer: () => DatabaseHelper.instance.insertarMovimiento(mov),
    );
  }

  @override
  Widget build(BuildContext context) {
    final etiquetaMes = nombreMesAnio(_mesActual);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 115),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kairo',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Resumen · $etiquetaMes',
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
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
          const SizedBox(height: 18),
          GlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 28,
            tint: const Color(0xFF38BDF8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Balance de $etiquetaMes',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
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
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x16FFFFFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x3338BDF8)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: Color(0xFF7DD3FC),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Balance extra',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Sobrante de meses anteriores',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatoMoneda(_balanceExtra),
                        style: const TextStyle(
                          color: Color(0xFF7DD3FC),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                GraficoDona(datos: _porCategoria),
                const SizedBox(width: 18),
                Expanded(
                  child: _porCategoria.isEmpty
                      ? const Text(
                          'Sin gastos en este mes. Registra uno para ver el grafico.',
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
          Text(
            'Movimientos de $etiquetaMes',
            style: const TextStyle(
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
                    'Aun no hay movimientos en este mes',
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
                child: Dismissible(
                  key: ValueKey('home_${mov.id}'),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => confirmarEliminacion(
                    context,
                    titulo: 'Eliminar movimiento',
                    mensaje:
                        '¿Seguro que deseas eliminar "${mov.titulo}" (${formatoMoneda(mov.monto)})?',
                  ),
                  onDismissed: (_) => _eliminar(mov, pedirConfirmacion: false),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: const Color(0x66FB7185),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white,
                    ),
                  ),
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
                              color: colorCategoria(mov.categoria)
                                  .withValues(alpha: 0.22),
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
                                  overflow: TextOverflow.ellipsis,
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
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _eliminar(mov),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white54,
                                size: 19,
                              ),
                            ),
                          ),
                        ],
                      ),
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
              color: color.withValues(alpha: 0.22),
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