import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<TaskViewModel>(context, listen: false).loadData();
    });
  }


  void _showAddUserDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un collaborateur'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Nom de l'utilisateur"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<TaskViewModel>(
                  context,
                  listen: false,
                ).addUser(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showTaskBottomSheet(
    BuildContext context, {
    Map<String, dynamic>? taskToEdit,
  }) {
    final vm = Provider.of<TaskViewModel>(context, listen: false);
    final titreCtrl = TextEditingController(text: taskToEdit?['titre'] ?? '');
    final descCtrl = TextEditingController(
      text: taskToEdit?['description'] ?? '',
    );

    DateTime selectedDate = taskToEdit != null
        ? DateTime.parse(taskToEdit['dateEcheance'])
        : DateTime.now();

    String assignedUser = taskToEdit?['username'] ?? vm.currentUser;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                taskToEdit == null ? 'Nouvelle Tâche' : 'Modifier la Tâche',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              TextField(
                controller: titreCtrl,
                decoration: const InputDecoration(labelText: 'Titre'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Assigner à :", style: TextStyle(fontSize: 16)),
                  DropdownButton<String>(
                    value: vm.users.contains(assignedUser)
                        ? assignedUser
                        : vm.users.first,
                    items: vm.users.map((String user) {
                      return DropdownMenuItem<String>(
                        value: user,
                        child: Text(user),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        setModalState(() => assignedUser = newValue);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Échéance : ${selectedDate.toIso8601String().split('T')[0]}",
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Choisir'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null)
                        setModalState(() => selectedDate = picked);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: () async {
                  if (titreCtrl.text.isNotEmpty) {
                    if (taskToEdit == null) {
                     
                      await vm.addTaskWithUser(
                        titreCtrl.text,
                        descCtrl.text,
                        selectedDate,
                        assignedUser,
                      );
                    } else {
              
                      await vm.editTaskWithUser(
                        taskToEdit['id'],
                        titreCtrl.text,
                        descCtrl.text,
                        selectedDate,
                        assignedUser,
                      );
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  taskToEdit == null ? 'Créer' : 'Mettre à jour',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();
    String initial = vm.currentUser.isNotEmpty
        ? vm.currentUser[0].toUpperCase()
        : "S";

    final displayedTasks = vm.tasks
        .where((t) => t['username'] == vm.currentUser)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Tâches de : ${vm.currentUser}'), 
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.storage, color: Colors.white),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("🔍 Contenu de SQLite"),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "👥 TABLE USERS :",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text(vm.users.toString()),
                        const SizedBox(height: 15),
                        const Text(
                          "📝 TABLE TASKS :",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        ...vm.tasks.map(
                          (task) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              "ID: ${task['id']} | ${task['titre']} -> Assigné à: ${task['username']} (Terminé: ${task['terminee']})",
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Fermer"),
                    ),
                  ],
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'add_user') {
                _showAddUserDialog(context);
              } else {
                vm.changeCurrentUser(
                  value,
                ); 
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.blueAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            itemBuilder: (context) => [
              ...vm.users.map(
                (user) => PopupMenuItem(
                  value: user,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            user == vm.currentUser
                                ? Icons.check_circle
                                : Icons.account_circle,
                            color: user == vm.currentUser
                                ? Colors.green
                                : Colors.grey,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            user,
                            style: TextStyle(
                              fontWeight: user == vm.currentUser
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      
                      if (user != 'Seyna')
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: () {
                            Navigator.pop(context); 
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text(
                                  "Supprimer le collaborateur ?",
                                ),
                                content: Text(
                                  "Cela supprimera également toutes les tâches assignées à $user.",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Annuler"),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    onPressed: () {
                                      vm.deleteUser(user);
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      "Supprimer",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'add_user',
                child: Row(
                  children: [
                    Icon(Icons.person_add, color: Colors.blueAccent),
                    SizedBox(width: 10),
                    Text(
                      'Ajouter un utilisateur',
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : displayedTasks.isEmpty
          ? const Center(
              child: Text(
                "Aucune tâche assignée à cet utilisateur.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: displayedTasks.length,
              itemBuilder: (context, index) {
                final task = displayedTasks[index];
                bool isTerminee = task['terminee'] == 1;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: isTerminee,
                      onChanged: (val) =>
                          vm.toggleStatus(task['id'], isTerminee),
                    ),
                    title: Text(
                      task['titre'],
                      style: TextStyle(
                        decoration: isTerminee
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(
                      "${task['description']}\nÉchéance : ${task['dateEcheance']}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () =>
                              _showTaskBottomSheet(context, taskToEdit: task),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => vm.deleteTask(task['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskBottomSheet(context),
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
