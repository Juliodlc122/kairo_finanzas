import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/movimiento.dart';
import '../utils/formatos.dart';
import '../widgets/confirmar_dialogo.dart';
import '../widgets/glass_card.dart';
import '../widgets/modal_movimiento.dart';

class MovimientosScreen extends StatefulWidget {
  const MovimientosScreen({super.key});

  @override
  State<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends State<MovimientosScreen> {
  final _busquedaCtrl = TextEditingController();
  String _filtro = 'todos';
  bool _soloMes = true;
  double _ingresosMes = 0;
  double _gastosMes = 0;
  double _balanceMes = 0;
  List<Movimiento> _lista = [];

  @override
  void initState() {
    super.initState();
    _cargar();
    DatabaseHelper.instance.cambios.addListener(_cargar);
    DatabaseHelper.instance.mesSeleccionado.addListener(_cargar);
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    DatabaseHelper.instance.cambios.removeListener(_cargar);
    DatabaseHelper.instance.mesSeleccionado.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final mes =
        _soloMes ? claveMes(DatabaseHelper.instance.mesSeleccionado.value) : null;

    final datos = await DatabaseHelper.instance.obtenerMovimientos(
      tipo: _filtro,
      busqueda: _busquedaCtrl.text,
      mes: mes,
    );
    final resumen = await DatabaseHelper.instance.obtenerResumen(mes: mes);

    if (!mounted) return;
    setState(() {
      _lista = datos;
      _ingresosMes = resumen['ingresos'] ?? 0;
      _gastosMes = resumen['gastos'] ?? 0;
      _balanceMes = resumen['balance'] ?? 0;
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
      setState(() => _lista.removeWhere((e) => e.id == mov.id));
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
    final fechaMes = DatabaseHelper.instance.mesSeleccionado.value;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historial',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() => _soloMes = !_soloMes);
                    _cargar();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _soloMes
                          ? const Color(0x2E38BDF8)
                          : const Color(0x18FFFFFF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _soloMes
                            ? const Color(0xFF38BDF8)
                            : const Color(0x28FFFFFF),
                      ),
                    ),
                    child: Text(
                      _soloMes ? 'Por mes' : 'Todo',
                      style: TextStyle(
                        color: _soloMes
                            ? const Color(0xFF7DD3FC)
                            : Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_soloMes) ...[
              GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                borderRadius: 18,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => DatabaseHelper.instance.cambiarMes(-1),
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.white,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => DatabaseHelper.instance.irMesActual(),
                      child: Text(
                        nombreMesAnio(fechaMes),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => DatabaseHelper.instance.cambiarMes(1),
                      icon: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 18,
              child: Row(
                children: [
                  Expanded(
                    child: _ResumenMini(
                      titulo: 'Ingresos',
                      valor: formatoMoneda(_ingresosMes),
                      color: const Color(0xFF34D399),
                    ),
                  ),
                  Expanded(
                    child: _ResumenMini(
                      titulo: 'Gastos',
                      valor: formatoMoneda(_gastosMes),
                      color: const Color(0xFFFB7185),
                    ),
                  ),
                  Expanded(
                    child: _ResumenMini(
                      titulo: 'Balance',
                      valor: formatoMoneda(_balanceMes),
                      color: const Color(0xFF38BDF8),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              borderRadius: 18,
              child: TextField(
                controller: _busquedaCtrl,
                onChanged: (_) => _cargar(),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  icon: Icon(Icons.search_rounded, color: Colors.white60),
                  hintText: 'Buscar por nombre o categoria...',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ChipFiltro(
                  texto: 'Todos',
                  activo: _filtro == 'todos',
                  onTap: () {
                    _filtro = 'todos';
                    _cargar();
                  },
                ),
                const SizedBox(width: 8),
                _ChipFiltro(
                  texto: 'Ingresos',
                  activo: _filtro == 'ingreso',
                  onTap: () {
                    _filtro = 'ingreso';
                    _cargar();
                  },
                ),
                const SizedBox(width: 8),
                _ChipFiltro(
                  texto: 'Gastos',
                  activo: _filtro == 'gasto',
                  onTap: () {
                    _filtro = 'gasto';
                    _cargar();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _lista.isEmpty
                  ? Center(
                      child: Text(
                        _soloMes
                            ? 'Sin movimientos en ${nombreMesAnio(fechaMes)}'
                            : 'Sin resultados',
                        style: const TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 115),
                      itemCount: _lista.length,
                      itemBuilder: (context, index) {
                        final mov = _lista[index];
                        final esIngreso = mov.tipo == 'ingreso';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey('hist_${mov.id}'),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) => confirmarEliminacion(
                              context,
                              titulo: 'Eliminar movimiento',
                              mensaje:
                                  '¿Seguro que deseas eliminar "${mov.titulo}" (${formatoMoneda(mov.monto)})?',
                            ),
                            onDismissed: (_) =>
                                _eliminar(mov, pedirConfirmacion: false),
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
                              onTap: () =>
                                  mostrarModalMovimiento(context, editar: mov),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumenMini extends StatelessWidget {
  final String titulo;
  final String valor;
  final Color color;

  const _ResumenMini({
    required this.titulo,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          titulo,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
        const SizedBox(height: 3),
        Text(
          valor,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  final String texto;
  final bool activo;
  final VoidCallback onTap;

  const _ChipFiltro({
    required this.texto,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? const Color(0xFF38BDF8) : const Color(0x18FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: activo ? const Color(0xFF7DD3FC) : const Color(0x28FFFFFF),
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: activo ? const Color(0xFF041022) : Colors.white70,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}