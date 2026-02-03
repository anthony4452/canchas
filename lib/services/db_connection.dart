import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBConnection {
  // Generando un constructor para el llamado
  static final DBConnection instance = DBConnection.internal();
  factory DBConnection() => instance;

  // referencias internas
  DBConnection.internal();

  // crear un llamado de la libreria sqflite
  static Database? database;

  // funcion para crear la conexion
  Future<Database> get db async {
    // retorna la conexion si ya existia una antes
    if (database != null) return database!;
    database = await inicializarDb(); // inicializa la conexion en la funcion
    return database!; // retorna la conexion con la nueva conexion
  }

  Future<Database> inicializarDb() async {
    final rutaDb = await getDatabasesPath();
    final rutaFinal = join(
      rutaDb,
      'gestion.db',
    ); // /data/emulated/0/gestion/gestion.db

    return await openDatabase(
      rutaFinal,
      version: 1,
      onCreate: (Database db, int version) async {
        // crear todos los scripts de la base de datos (tablas y/o datos iniciales)

        await db.execute('''
          CREATE TABLE usuarios (
            id_usuario INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT,
            email TEXT,
            password TEXT,
            estado TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE clientes (
            id_cliente INTEGER PRIMARY KEY AUTOINCREMENT,
            cedula TEXT,
            nombre TEXT,
            telefono TEXT,
            email TEXT,
            estado TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE canchas (
            id_cancha INTEGER PRIMARY KEY AUTOINCREMENT,
            tipo TEXT,
            precio_hora REAL,
            estado TEXT,
            ubicacion TEXT,
            capacidad INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE reservas (
            id_reserva INTEGER PRIMARY KEY AUTOINCREMENT,
            fecha TEXT,
            hora_inicio TEXT,
            hora_fin TEXT,
            id_cliente INTEGER,
            id_cancha INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE pagos (
            id_pago INTEGER PRIMARY KEY AUTOINCREMENT,
            id_reserva INTEGER,
            monto REAL,
            metodo_pago TEXT,
            estado_pago TEXT,
            fecha_pago TEXT
          )
        ''');

        await db.insert('usuarios', {
          'nombre': 'Anthony',
          'email': 'anthony@gmail.com',
          'password': 'anthoo123',
          'estado': 'ACTIVO',
        });
      },
    );
  }
}
