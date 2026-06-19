import 'user.dart';

class Task {
  int? id;
  String titre;
  String description;
  DateTime dateEcheance;
  bool terminee;
  User? user; // L'utilisateur à qui appartient la tâche

  Task({
    this.id,
    required this.titre,
    required this.description,
    required this.dateEcheance,
    this.terminee = false,
    this.user,
  });

  // Convertit le JSON de Spring Boot en objet Task
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      titre: json['titre'] ?? '',
      description: json['description'] ?? '',
      dateEcheance: DateTime.parse(json['dateEcheance']),
      terminee: json['terminee'] ?? false,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  // Convertit l'objet Task en JSON pour Spring Boot
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'dateEcheance': dateEcheance.toIso8601String().split(
        'T',
      )[0], // Format YYYY-MM-DD
      'terminee': terminee,
      if (user != null) 'user': user!.toJson(),
    };
  }
}
