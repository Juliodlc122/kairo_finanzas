import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/movimiento.dart';
import '../utils/formatos.dart';
import 'glass_card.dart';

Future<void> mostrarModalMovimiento(
  BuildContext context, {
  Movimiento? editar,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FormularioMovimiento(editar: editar),
  );
}

class _FormularioMovimiento extends StatefulWidget {
  final Movimiento? editar;

  const _FormularioMovimiento({this.editar});

  @override
  State<_FormularioMovimiento> createState() => _FormularioMovimientoState();
}

class _FormularioMovimientoState extends State<_FormularioMovimiento> {
  final _tituloCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  String _tipo = 'gasto';
  String _categoria = 'Comida';
  late DateTime _fecha;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.editar != null) {
      _tituloCtrl.text = widget.editar!.titulo;
      _montoCtrl.text = widget.editar!.monto.toStringAsFixed(2);
      _tipo = widget.editar!.tipo;
      _categoria = widget.editar!.categoria;
      _fecha = DateTime.tryParse(widget.editar!.fecha) ?? DateTime.now();
    } else {
      _fecha = DateTime.now();
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  void _limpiarError() {
    if (_error != null) {
      setState(() => _error = null);
    }
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF38BDF8),
              onPrimary: Color(0xFF041022),
              surface: Color(0xFF0A1630),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (elegida != null) {
      setState(() => _fecha = elegida);
    }
  }

  Future<void> _guardar() async {
    final titulo = _tituloCtrl.text.trim();
    final monto = double.tryParse(_montoCtrl.text.replaceAll(',', '.')) ?? 0;

    if (titulo.isEmpty) {
      setState(() => _error = 'Escribe una descripcion para el movimiento');
      return;
    }

    if (monto <= 0) {
      setState(() => _error = 'Ingresa un monto valido mayor a 0');
      return;
    }

    final mov = Movimiento(
      id: widget.editar?.id,
      titulo: titulo,
      monto: monto,
      tipo: _tipo,
      categoria: _categoria,
      fecha: _fecha.toIso8601String(),
    );

    if (widget.editar == null) {
      await DatabaseHelper.instance.insertarMovimiento(mov);
    } else {
      await DatabaseHelper.instance.actualizarMovimiento(mov);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _eliminar() async {
    if (widget.editar?.id != null) {
      await DatabaseHelper.instance.eliminarMovimiento(widget.editar!.id!);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categorias = _tipo == 'gasto' ? categoriasGasto : categoriasIngreso;
    if (!categorias.contains(_categoria)) {
      _categoria = categorias.first;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: GlassCard(
        borderRadius: 28,
        blur: 24,
        tint: const Color(0xFF1E3A8A),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.editar == null
                        ? 'Nuevo movimiento'
                        : 'Editar movimiento',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (widget.editar != null)
                    IconButton(
                      onPressed: _eliminar,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFFB7185),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _BotonTipo(
                      texto: 'Gasto',
                      activo: _tipo == 'gasto',
                      colorActivo: const Color(0xFFFB7185),
                      onTap: () => setState(() {
                        _tipo = 'gasto';
                        _categoria = categoriasGasto.first;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BotonTipo(
                      texto: 'Ingreso',
                      activo: _tipo == 'ingreso',
                      colorActivo: const Color(0xFF34D399),
                      onTap: () => setState(() {
                        _tipo = 'ingreso';
                        _categoria = categoriasIngreso.first;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _tituloCtrl,
                onChanged: (_) => _limpiarError(),
                style: const TextStyle(color: Colors.white),
                decoration: _estiloInput('Descripcion (ej. Supermercado)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _montoCtrl,
                      onChanged: (_) => _limpiarError(),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      decoration: _estiloInput('Monto'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _elegirFecha,
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x2EFFFFFF)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: Color(0xFF38BDF8),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formatoFecha(_fecha.toIso8601String()),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Categoria',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categorias.map((cat) {
                  final sel = cat == _categoria;
                  return GestureDetector(
                    onTap: () => setState(() => _categoria = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF38BDF8)
                            : const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: sel
                              ? const Color(0xFF7DD3FC)
                              : const Color(0x26FFFFFF),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            iconoCategoria(cat),
                            size: 16,
                            color: sel ? const Color(0xFF041022) : Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cat,
                            style: TextStyle(
                              color:
                                  sel ? const Color(0xFF041022) : Colors.white,
                              fontWeight:
                                  sel ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x33FB7185),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFB7185)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFFB7185),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: const Color(0xFF041022),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Guardar',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _estiloInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54),
      filled: true,
      fillColor: const Color(0x1AFFFFFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0x2EFFFFFF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0x2EFFFFFF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF38BDF8)),
      ),
    );
  }
}

class _BotonTipo extends StatelessWidget {
  final String texto;
  final bool activo;
  final Color colorActivo;
  final VoidCallback onTap;

  const _BotonTipo({
    required this.texto,
    required this.activo,
    required this.colorActivo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: activo
              ? colorActivo.withValues(alpha: 0.25)
              : const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: activo ? colorActivo : const Color(0x26FFFFFF),
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: activo ? colorActivo : Colors.white70,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}