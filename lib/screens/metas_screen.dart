import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/meta.dart';
import '../utils/formatos.dart';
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

  void _abrirNuevaMeta() {
    final nombreCtrl = TextEditingController();
    final objetivoCtrl = TextEditingController();
    String iconoSel = 'viaje';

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
                    const Text(
                      'Nueva meta de ahorro',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nombreCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: _decoracion('Nombre (ej. Laptop nueva)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: objetivoCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _decoracion('Monto objetivo'),
                    ),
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
                          if (nom.isEmpty || obj <= 0) return;

                          await DatabaseHelper.instance.insertarMeta(
                            Meta(
                              nombre: nom,
                              objetivo: obj,
                              actual: 0,
                              icono: iconoSel,
                            ),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF38BDF8),
                          foregroundColor: const Color(0xFF041022),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Crear meta',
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

  void _abrirAbono(Meta meta) {
    final montoCtrl = TextEditingController();
    bool descontarBalance = true;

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
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: _decoracion('Monto a abonar'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: descontarBalance,
                      activeColor: const Color(0xFF38BDF8),
                      title: const Text(
                        'Registrar como gasto en balance',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      onChanged: (v) =>
                          setModalState(() => descontarBalance = v),
                    ),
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
                          if (monto <= 0) return;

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
                  onTap: _abrirNuevaMeta,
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
                                        borderRadius: BorderRadius.circular(14),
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
                                    IconButton(
                                      onPressed: () async {
                                        if (meta.id != null) {
                                          await DatabaseHelper.instance
                                              .eliminarMeta(meta.id!);
                                        }
                                      },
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