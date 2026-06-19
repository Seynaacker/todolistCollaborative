import 'package:flutter/material.dart';
import '../services/database_helper.dart';

class TaskViewModel extends ChangeNotifier {
  List<Map<String, dynamic>> _tasks = [];
  List<String> _users = ['Seyna'];
  String _currentUser = 'Seyna';
  bool _isLoading = false;

  List<Map<String, dynamic>> get tasks => _tasks;
  List<String> get users => _users;
  String get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _users = await DatabaseHelper.instance.getUsers();
    if (!_users.contains(_currentUser) && _users.isNotEmpty) {
      _currentUser = _users.first;
    }
    _tasks = await DatabaseHelper.instance.getTasks();

    _isLoading = false;
    notifyListeners();
  }

  void changeCurrentUser(String username) {
    _currentUser = username;
    notifyListeners();
  }

  Future<void> addUser(String username) async {
    if (username.trim().isEmpty) return;
    await DatabaseHelper.instance.insertUser(username.trim());
    await loadData();
  }

  // AJOUT : Permet d'ajouter une tâche au collaborateur de son choix
  Future<void> addTaskWithUser(String titre, String desc, DateTime date, String username) async {
    String dateStr = date.toIso8601String().split('T')[0];
    await DatabaseHelper.instance.insertTask(titre, desc, dateStr, username);
    await loadData();
  }

  // AJOUT : Permet de modifier une tâche (et éventuellement changer son attribution)
  Future<void> editTaskWithUser(int id, String titre, String desc, DateTime date, String username) async {
    String dateStr = date.toIso8601String().split('T')[0];
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'tasks',
      {'titre': titre, 'description': desc, 'dateEcheance': dateStr, 'username': username},
      where: 'id = ?',
      whereArgs: [id],
    );
    await loadData();
  }

  Future<void> toggleStatus(int id, bool currentStatus) async {
    await DatabaseHelper.instance.updateTaskStatus(id, !currentStatus);
    await loadData();
  }

  Future<void> deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    await loadData();
  }

  Future<void> deleteUser(String username) async {
    if (username == 'Seyna') return; 
    
    await DatabaseHelper.instance.deleteUser(username);

    if (_currentUser == username) {
      _currentUser = 'Seyna';
    }
    
    await loadData(); 
  }
}