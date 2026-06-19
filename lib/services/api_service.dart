import 'dart:convert';
import 'package:collaborative_todolist_front/models/user.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class ApiService {
  // Modifie 'localhost' par '10.0.2.2' si tu lances sur un énumérateur Android
  final String baseUrl = "http://192.168.122.1:8080/api";

  // Récupérer toutes les tâches
  Future<List<Task>> getTasks() async {
    final response = await http.get(Uri.parse('$baseUrl/tasks'));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((item) => Task.fromJson(item)).toList();
    } else {
      throw Exception("Impossible de charger les tâches");
    }
  }

  // Créer une nouvelle tâche
  Future<Task> createTask(Task task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Task.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Échec de la création de la tâche");
    }
  }

  // Mettre à jour le statut d'une tâche (Terminée ou non)
  Future<Task> updateTask(Task task) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tasks/${task.id}'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200) {
      return Task.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Échec de la modification");
    }
  }

  // Supprimer une tâche
  Future<void> deleteTask(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/tasks/$id'));

    if (response.statusCode != 200) {
      throw Exception("Échec de la suppression");
    }
  }

  // Récupérer tous les utilisateurs
  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((item) => User.fromJson(item)).toList();
    } else {
      throw Exception("Impossible de charger les utilisateurs");
    }
  }

  // Créer un nouvel utilisateur
  Future<User> createUser(User user) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Échec de la création de l'utilisateur");
    }
  }
}