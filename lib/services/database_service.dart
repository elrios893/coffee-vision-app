import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/prediction_history.dart';
import '../models/community_contribution.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final String path = join(documentsDirectory.path, 'coffee_predictions.db');

    return await openDatabase(
      path,
      version: 2, // Incrementado de 1 a 2 para agregar la nueva tabla
      onCreate: (Database db, int version) async {
        // Tabla de predicciones locales
        await db.execute('''
          CREATE TABLE predictions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            imagePath TEXT NOT NULL,
            prediction TEXT NOT NULL,
            confidence REAL NOT NULL,
            timestamp TEXT NOT NULL
          )
        ''');

        // Tabla de contribuciones a la base de datos comunitaria
        await db.execute('''
          CREATE TABLE contributions (
            id TEXT PRIMARY KEY,
            imagePath TEXT NOT NULL,
            prediction TEXT NOT NULL,
            confidence REAL NOT NULL,
            userFeedback TEXT NOT NULL,
            userComment TEXT,
            timestamp TEXT NOT NULL,
            location TEXT,
            uploaded INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          // Crear tabla de contribuciones si se está actualizando desde versión 1
          await db.execute('''
            CREATE TABLE contributions (
              id TEXT PRIMARY KEY,
              imagePath TEXT NOT NULL,
              prediction TEXT NOT NULL,
              confidence REAL NOT NULL,
              userFeedback TEXT NOT NULL,
              userComment TEXT,
              timestamp TEXT NOT NULL,
              location TEXT,
              uploaded INTEGER NOT NULL DEFAULT 0
            )
          ''');
        }
      },
    );
  }

  // Insert a new prediction
  Future<int> insertPrediction(PredictionHistory prediction) async {
    final db = await database;
    return await db.insert(
      'predictions',
      prediction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all predictions ordered by most recent first
  Future<List<PredictionHistory>> getAllPredictions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'predictions',
      orderBy: 'timestamp DESC',
    );

    return List.generate(maps.length, (i) {
      return PredictionHistory.fromMap(maps[i]);
    });
  }

  // Delete a prediction
  Future<int> deletePrediction(int id) async {
    final db = await database;
    return await db.delete(
      'predictions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get prediction count
  Future<int> getPredictionCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM predictions'),
    );
    return count ?? 0;
  }

  // === MÉTODOS PARA CONTRIBUCIONES COMUNITARIAS ===

  // Insertar una contribución en la cola local
  Future<int> insertContribution(CommunityContribution contribution) async {
    final db = await database;
    return await db.insert(
      'contributions',
      contribution.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Obtener contribuciones pendientes (no subidas)
  Future<List<CommunityContribution>> getPendingContributions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contributions',
      where: 'uploaded = ?',
      whereArgs: [0],
      orderBy: 'timestamp ASC',
    );

    return List.generate(maps.length, (i) {
      return CommunityContribution.fromMap(maps[i]);
    });
  }

  // Marcar una contribución como subida
  Future<int> markContributionAsUploaded(String id) async {
    final db = await database;
    return await db.update(
      'contributions',
      {'uploaded': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Obtener todas las contribuciones
  Future<List<CommunityContribution>> getAllContributions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contributions',
      orderBy: 'timestamp DESC',
    );

    return List.generate(maps.length, (i) {
      return CommunityContribution.fromMap(maps[i]);
    });
  }

  // Obtener conteo de contribuciones pendientes
  Future<int> getPendingContributionCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM contributions WHERE uploaded = 0'),
    );
    return count ?? 0;
  }

  // Eliminar una contribución
  Future<int> deleteContribution(String id) async {
    final db = await database;
    return await db.delete(
      'contributions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
