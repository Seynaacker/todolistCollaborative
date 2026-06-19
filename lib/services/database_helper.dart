import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gestion_taches.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Table des utilisateurs
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL
      )
    ''');

    // 2. Table des tâches (liées à un utilisateur par son nom)
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        description TEXT,
        dateEcheance TEXT NOT NULL,
        terminee INTEGER NOT NULL,
        username TEXT NOT NULL
      )
    ''');

    // On insère Seyna par défaut dès le premier démarrage
    await db.insert('users', {'username': 'Seyna'});
  }

  // Fonctions pour les Utilisateurs
  Future<int> insertUser(String username) async {
    final db = await instance.database;
    return await db.insert('users', {'username': username});
  }

  Future<List<String>> getUsers() async {
    final db = await instance.database;
    final res = await db.query('users');
    return res.map((row) => row['username'] as String).toList();
  }

  // Fonctions pour les Tâches
  Future<int> insertTask(String titre, String desc, String date, String username) async {
    final db = await instance.database;
    return await db.insert('tasks', {
      'titre': titre,
      'description': desc,
      'dateEcheance': date,
      'terminee': 0,
      'username': username
    });
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await instance.database;
    return await db.query('tasks', orderBy: 'id DESC');
  }

  Future<int> updateTaskStatus(int id, bool terminee) async {
    final db = await instance.database;
    return await db.update(
      'tasks',
      {'terminee': terminee ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateTask(int id, String titre, String desc, String date) async {
    final db = await instance.database;
    return await db.update(
      'tasks',
      {'titre': titre, 'description': desc, 'dateEcheance': date},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await instance.database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteUser(String username) async {
    final db = await instance.database;
    // 1. On supprime d'abord toutes les tâches de cet utilisateur
    await db.delete('tasks', where: 'username = ?', whereArgs: [username]);
    // 2. On supprime ensuite l'utilisateur lui-même
    await db.delete('users', where: 'username = ?', whereArgs: [username]);
  }
}