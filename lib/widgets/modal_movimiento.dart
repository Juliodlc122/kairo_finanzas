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

  @override
  void initState() {
    super.initState();
    if (widget.editar != null) {
      _tituloCtrl.text = widget.editar!.titulo;
      _montoCtrl.text = widget.editar!.monto.toStringAsFixed(2);
      _tipo = widget.editar!.tipo;
      _categoria = widget.editar!.categoria;
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final titulo = _tituloCtrl.text.trim();
    final monto = double.tryParse(_montoCtrl.text.replaceAll(',', '.')) ?? 0;

    if (titulo.isEmpty || monto <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa el titulo y un monto valido')),
      );
      return;
    }

    final mov = Movimiento(
      id: widget.editar?.id,
      titulo: titulo,
      monto: monto,
      tipo: _tipo,
      categoria: _categoria,
      fecha: widget.editar?.fecha ?? DateTime.now().toIso8601String(),
    );

    if (widget.editar == null) {
      await DatabaseHelper.instance.insertarMovimiento(mov);
    } else {
      await DatabaseHelper.instance.actualizarMovimiento(mov);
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
              const SizedBox(height: 16),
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
                style: const TextStyle(color: Colors.white),
                decoration: _estiloInput('Descripcion (ej. Supermercado)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _montoCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: _estiloInput('Monto'),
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
              ? Color.fromRGBO(
                  colorActivo.red, colorActivo.green, colorActivo.blue, 0.25)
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