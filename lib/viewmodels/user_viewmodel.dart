import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class UserViewModel extends ChangeNotifier {
  List<User> _users = [];
  User? _currentUser;
  bool _isLoading = false;

  List<User> get users => _users;
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // Charger les utilisateurs depuis l'API REST JSONPlaceholder (Exigence du Bonus !)
  Future<void> fetchUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/users'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        _users = body.map((item) => User.fromJson(item)).toList();
        
        if (_users.isNotEmpty && _currentUser == null) {
          _currentUser = _users.first; // Par défaut, le premier utilisateur (ex: Leanne Graham)
        }
      }
    } catch (e) {
      print("Erreur chargement utilisateurs bonus: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  // Permet d'ajouter un utilisateur localement à la liste pour le test
  void registerUser(String username, String email) {
    final newUser = User(
      id: _users.length + 1,
      username: username,
      email: email,
    );
    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
  }

  
}