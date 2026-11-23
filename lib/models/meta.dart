class Meta {
  final int? id;
  final String nombre;
  final double objetivo;
  final double actual;
  final String icono;

  Meta({
    this.id,
    required this.nombre,
    required this.objetivo,
    required this.actual,
    required this.icono,
  });

  double get progreso {
    if (objetivo <= 0) return 0.0;
    return (actual / objetivo).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'objetivo': objetivo,
      'actual': actual,
      'icono': icono,
    };
  }

  factory Meta.fromMap(Map<String, dynamic> map) {
    return Meta(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      objetivo: (map['objetivo'] as num).toDouble(),
      actual: (map['actual'] as num).toDouble(),
      icono: map['icono'] as String,
    );
  }
}