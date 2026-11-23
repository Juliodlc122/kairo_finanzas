class Movimiento {
  final int? id;
  final String titulo;
  final double monto;
  final String tipo; 
  final String categoria;
  final String fecha;

  Movimiento({
    this.id,
    required this.titulo,
    required this.monto,
    required this.tipo,
    required this.categoria,
    required this.fecha,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'monto': monto,
      'tipo': tipo,
      'categoria': categoria,
      'fecha': fecha,
    };
  }

  factory Movimiento.fromMap(Map<String, dynamic> map) {
    return Movimiento(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      monto: (map['monto'] as num).toDouble(),
      tipo: map['tipo'] as String,
      categoria: map['categoria'] as String,
      fecha: map['fecha'] as String,
    );
  }
}