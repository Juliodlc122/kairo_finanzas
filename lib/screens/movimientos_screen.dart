import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/movimiento.dart';
import '../utils/formatos.dart';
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
  List<Movimiento> _lista = [];

  @override
  void initState() {
    super.initState();
    _cargar();
    DatabaseHelper.instance.cambios.addListener(_cargar);
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    DatabaseHelper.instance.cambios.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final datos = await DatabaseHelper.instance.obtenerMovimientos(
      tipo: _filtro,
      busqueda: _busquedaCtrl.text,
    );
    if (!mounted) return;
    setState(() => _lista = datos);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Historial',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 12),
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
            const SizedBox(height: 14),
            Expanded(
              child: _lista.isEmpty
                  ? const Center(
                      child: Text(
                        'Sin resultados',
                        style: TextStyle(color: Colors.white54),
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
                            key: ValueKey(mov.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) async {
                              if (mov.id != null) {
                                await DatabaseHelper.instance
                                    .eliminarMovimiento(mov.id!);
                              }
                            },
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