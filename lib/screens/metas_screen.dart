import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/meta.dart';
import '../utils/formatos.dart';
import '../widgets/confirmar_dialogo.dart';
import '../widgets/glass_card.dart';

class MetasScreen extends StatefulWidget {
  const MetasScreen({super.key});

  @override
  State<MetasScreen> createState() => _MetasScreenState();
}

class _MetasScreenState extends State<MetasScreen> {
  List<Meta> _metas = [];

  @override
  void initState() {
    super.initState();
    _cargar();
    DatabaseHelper.instance.cambios.addListener(_cargar);
  }

  @override
  void dispose() {
    DatabaseHelper.instance.cambios.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final datos = await DatabaseHelper.instance.obtenerMetas();
    if (!mounted) return;
    setState(() => _metas = datos);
  }

  Future<void> _eliminarMeta(Meta meta) async {
    if (meta.id == null) return;
    final messenger = ScaffoldMessenger.of(context);

    final ok = await confirmarEliminacion(
      context,
      titulo: 'Eliminar meta',
      mensaje: '¿Seguro que deseas eliminar la meta "${meta.nombre}"?',
    );
    if (!ok) return;

    await DatabaseHelper.instance.eliminarMeta(meta.id!);

    mostrarSnackDeshacer(
      messenger,
      mensaje: 'Meta eliminada: ${meta.nombre}',
      onDeshacer: () => DatabaseHelper.instance.insertarMeta(meta),
    );
  }

  void _abrirModalMeta({Meta? editar}) {
    final nombreCtrl = TextEditingController(text: editar?.nombre ?? '');
    final objetivoCtrl = TextEditingController(
      text: editar != null ? editar.objetivo.toStringAsFixed(2) : '',
    );
    final actualCtrl = TextEditingController(
      text: editar != null ? editar.actual.toStringAsFixed(2) : '0',
    );
    String iconoSel = editar?.icono ?? 'viaje';
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 14,
                right: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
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
                      Text(
                        editar == null
                            ? 'Nueva meta de ahorro'
                            : 'Editar meta',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: nombreCtrl,
                        onChanged: (_) {
                          if (error != null) setModalState(() => error = null);
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: _decoracion('Nombre (ej. Laptop nueva)'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: objetivoCtrl,
                        onChanged: (_) {
                          if (error != null) setModalState(() => error = null);
                        },
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: Colors.white),
                        decoration: _decoracion('Monto objetivo total'),
                      ),
                      if (editar != null) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: actualCtrl,
                          onChanged: (_) {
                            if (error != null) {
                              setModalState(() => error = null);
                            }
                          },
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: _decoracion('Monto ahorrado actual'),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        children: iconosMeta.entries.map((e) {
                          final sel = e.key == iconoSel;
                          return GestureDetector(
                            onTap: () => setModalState(() => iconoSel = e.key),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: sel
                                    ? const Color(0xFF38BDF8)
                                    : const Color(0x1AFFFFFF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                e.value,
                                color: sel
                                    ? const Color(0xFF041022)
                                    : Colors.white,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          error!,
                          style: const TextStyle(
                            color: Color(0xFFFB7185),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            final nom = nombreCtrl.text.trim();
                            final obj = double.tryParse(
                                  objetivoCtrl.text.replaceAll(',', '.'),
                                ) ??
                                0;
                            final act = editar != null
                                ? (double.tryParse(
                                      actualCtrl.text.replaceAll(',', '.'),
                                    ) ??
                                    -1)
                                : 0.0;

                            if (nom.isEmpty) {
                              setModalState(
                                () => error = 'Escribe un nombre para la meta',
                              );
                              return;
                            }
                            if (obj <= 0) {
                              setModalState(
                                () => error = 'Ingresa un monto total mayor a 0',
                              );
                              return;
                            }
                            if (act < 0) {
                              setModalState(
                                () => error = 'El monto actual no puede ser negativo',
                              );
                              return;
                            }

                            final meta = Meta(
                              id: editar?.id,
                              nombre: nom,
                              objetivo: obj,
                              actual: act,
                              icono: iconoSel,
                            );

                            if (editar == null) {
                              await DatabaseHelper.instance.insertarMeta(meta);
                            } else {
                              await DatabaseHelper.instance.actualizarMeta(meta);
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            foregroundColor: const Color(0xFF041022),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            editar == null ? 'Crear meta' : 'Guardar cambios',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _abrirAbono(Meta meta) {
    final montoCtrl = TextEditingController();
    bool descontarBalance = true;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 14,
                right: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: GlassCard(
                borderRadius: 28,
                blur: 24,
                tint: const Color(0xFF1E3A8A),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Abonar a ${meta.nombre}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: montoCtrl,
                      onChanged: (_) {
                        if (error != null) setModalState(() => error = null);
                      },
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _decoracion('Monto a abonar'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: descontarBalance,
                      activeThumbColor: const Color(0xFF38BDF8),
                      title: const Text(
                        'Registrar como gasto en balance',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      onChanged: (v) =>
                          setModalState(() => descontarBalance = v),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        error!,
                        style: const TextStyle(
                          color: Color(0xFFFB7185),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          final monto = double.tryParse(
                                montoCtrl.text.replaceAll(',', '.'),
                              ) ??
                              0;
                          if (monto <= 0) {
                            setModalState(
                              () => error = 'Ingresa un monto valido mayor a 0',
                            );
                            return;
                          }

                          await DatabaseHelper.instance.abonarMeta(
                            meta,
                            monto,
                            descontarBalance,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF34D399),
                          foregroundColor: const Color(0xFF041022),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Confirmar abono',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _decoracion(String hint) {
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Metas',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => _abrirModalMeta(),
                  child: const GlassCard(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    borderRadius: 16,
                    child: Row(
                      children: [
                        Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 4),
                        Text(
                          'Nueva',
                          style: TextStyle(
                            color: Colors.white,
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
            Expanded(
              child: _metas.isEmpty
                  ? const Center(
                      child: Text(
                        'Crea tu primera meta de ahorro',
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 115),
                      itemCount: _metas.length,
                      itemBuilder: (context, index) {
                        final meta = _metas[index];
                        final porcentaje = (meta.progreso * 100).round();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: GestureDetector(
                            onTap: () => _abrirModalMeta(editar: meta),
                            child: GlassCard(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0x2638BDF8),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Icon(
                                          iconosMeta[meta.icono] ??
                                              Icons.flag_rounded,
                                          color: const Color(0xFF38BDF8),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              meta.nombre,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              '${formatoMoneda(meta.actual)} de ${formatoMoneda(meta.objetivo)}',
                                              style: const TextStyle(
                                                color: Colors.white60,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '$porcentaje%',
                                        style: const TextStyle(
                                          color: Color(0xFF38BDF8),
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: meta.progreso,
                                      minHeight: 8,
                                      backgroundColor: const Color(0x1FFFFFFF),
                                      valueColor: const AlwaysStoppedAnimation(
                                        Color(0xFF38BDF8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => _abrirAbono(meta),
                                        icon: const Icon(
                                          Icons.add_circle_outline_rounded,
                                          size: 18,
                                          color: Color(0xFF34D399),
                                        ),
                                        label: const Text(
                                          'Abonar',
                                          style: TextStyle(
                                            color: Color(0xFF34D399),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () =>
                                                _abrirModalMeta(editar: meta),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              color: Color(0xFF7DD3FC),
                                              size: 20,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                _eliminarMeta(meta),
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.white54,
                                              size: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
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