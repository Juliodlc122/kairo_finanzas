import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/meta.dart';
import '../models/movimiento.dart';

typedef TotalesMap = Map<String, double>;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  final ValueNotifier<int> cambios = ValueNotifier<int>(0);
  final ValueNotifier<DateTime> mesSeleccionado = ValueNotifier<DateTime>(
    DateTime(DateTime.now().year, DateTime.now().month),
  );

  DatabaseHelper._init();

  void cambiarMes(int delta) {
    final actual = mesSeleccionado.value;
    mesSeleccionado.value = DateTime(actual.year, actual.month + delta);
  }

  void irMesActual() {
    final hoy = DateTime.now();
    mesSeleccionado.value = DateTime(hoy.year, hoy.month);
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kairo_finanzas.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movimientos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        monto REAL NOT NULL,
        tipo TEXT NOT NULL,
        categoria TEXT NOT NULL,
        fecha TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE metas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        objetivo REAL NOT NULL,
        actual REAL NOT NULL,
        icono TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertarMovimiento(Movimiento mov) async {
    final db = await database;
    final id = await db.insert(
      'movimientos',
      mov.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    cambios.value++;
    return id;
  }

  Future<int> actualizarMovimiento(Movimiento mov) async {
    final db = await database;
    final res = await db.update(
      'movimientos',
      mov.toMap(),
      where: 'id = ?',
      whereArgs: [mov.id],
    );
    cambios.value++;
    return res;
  }

  Future<int> eliminarMovimiento(int id) async {
    final db = await database;
    final res = await db.delete(
      'movimientos',
      where: 'id = ?',
      whereArgs: [id],
    );
    cambios.value++;
    return res;
  }

  Future<List<Movimiento>> obtenerMovimientos({
    String? tipo,
    String? busqueda,
    String? mes,
    int? limite,
  }) async {
    final db = await database;
    final whereList = <String>[];
    final args = <dynamic>[];

    if (mes != null && mes.isNotEmpty) {
      whereList.add('fecha LIKE ?');
      args.add('$mes%');
    }

    if (tipo != null && tipo != 'todos') {
      whereList.add('tipo = ?');
      args.add(tipo);
    }

    if (busqueda != null && busqueda.trim().isNotEmpty) {
      whereList.add('(titulo LIKE ? OR categoria LIKE ?)');
      args.add('%${busqueda.trim()}%');
      args.add('%${busqueda.trim()}%');
    }

    final result = await db.query(
      'movimientos',
      where: whereList.isEmpty ? null : whereList.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'fecha DESC, id DESC',
      limit: limite,
    );

    return result.map((e) => Movimiento.fromMap(e)).toList();
  }

  Future<TotalesMap> obtenerResumen({String? mes}) async {
    final db = await database;
    final filtroMes = mes != null && mes.isNotEmpty;

    final ingRes = await db.rawQuery(
      filtroMes
          ? "SELECT COALESCE(SUM(monto), 0) as total FROM movimientos WHERE tipo = 'ingreso' AND fecha LIKE ?"
          : "SELECT COALESCE(SUM(monto), 0) as total FROM movimientos WHERE tipo = 'ingreso'",
      filtroMes ? ['$mes%'] : null,
    );

    final gasRes = await db.rawQuery(
      filtroMes
          ? "SELECT COALESCE(SUM(monto), 0) as total FROM movimientos WHERE tipo = 'gasto' AND fecha LIKE ?"
          : "SELECT COALESCE(SUM(monto), 0) as total FROM movimientos WHERE tipo = 'gasto'",
      filtroMes ? ['$mes%'] : null,
    );

    final ingresos = (ingRes.first['total'] as num).toDouble();
    final gastos = (gasRes.first['total'] as num).toDouble();

    return {
      'ingresos': ingresos,
      'gastos': gastos,
      'balance': ingresos - gastos,
    };
  }

  Future<double> obtenerBalanceExtra(String mesActual) async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT COALESCE(SUM(sobrante), 0) as extra
      FROM (
        SELECT SUM(CASE WHEN tipo = 'ingreso' THEN monto ELSE -monto END) as sobrante
        FROM movimientos
        WHERE SUBSTR(fecha, 1, 7) < ?
        GROUP BY SUBSTR(fecha, 1, 7)
      )
      WHERE sobrante > 0
    ''', [mesActual]);

    return (res.first['extra'] as num).toDouble();
  }

  Future<TotalesMap> obtenerGastosPorCategoria({String? mes}) async {
    final db = await database;
    final filtroMes = mes != null && mes.isNotEmpty;

    final result = await db.rawQuery(
      filtroMes
          ? '''
            SELECT categoria, SUM(monto) as total
            FROM movimientos
            WHERE tipo = 'gasto' AND fecha LIKE ?
            GROUP BY categoria
            ORDER BY total DESC
          '''
          : '''
            SELECT categoria, SUM(monto) as total
            FROM movimientos
            WHERE tipo = 'gasto'
            GROUP BY categoria
            ORDER BY total DESC
          ''',
      filtroMes ? ['$mes%'] : null,
    );

    final mapa = <String, double>{};
    for (final row in result) {
      mapa[row['categoria'] as String] = (row['total'] as num).toDouble();
    }
    return mapa;
  }

  Future<int> insertarMeta(Meta meta) async {
    final db = await database;
    final id = await db.insert(
      'metas',
      meta.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    cambios.value++;
    return id;
  }

  Future<int> actualizarMeta(Meta meta) async {
    final db = await database;
    final res = await db.update(
      'metas',
      meta.toMap(),
      where: 'id = ?',
      whereArgs: [meta.id],
    );
    cambios.value++;
    return res;
  }

  Future<List<Meta>> obtenerMetas() async {
    final db = await database;
    final result = await db.query('metas', orderBy: 'id DESC');
    return result.map((e) => Meta.fromMap(e)).toList();
  }

  Future<int> eliminarMeta(int id) async {
    final db = await database;
    final res = await db.delete('metas', where: 'id = ?', whereArgs: [id]);
    cambios.value++;
    return res;
  }

  Future<void> abonarMeta(Meta meta, double monto, bool registrarGasto) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'metas',
        {'actual': meta.actual + monto},
        where: 'id = ?',
        whereArgs: [meta.id],
      );

      if (registrarGasto) {
        await txn.insert('movimientos', {
          'titulo': 'Abono: ${meta.nombre}',
          'monto': monto,
          'tipo': 'gasto',
          'categoria': 'Ahorro',
          'fecha': DateTime.now().toIso8601String(),
        });
      }
    });
    cambios.value++;
  }
}