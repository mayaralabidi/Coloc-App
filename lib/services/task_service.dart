import '../models/task_model.dart';
import 'package:uuid/uuid.dart';

class TaskService {
  final _uuid = const Uuid();

  Future<List<TaskModel>> fetchTasks() async {
    // Mock fetch
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      TaskModel(
        id: _uuid.v4(),
        title: "Faire la vaisselle",
        description: "",
        assignedToId: "Tom", // Will be mapped in UI or matched
        dueDate: DateTime.now(),
        category: "Vaisselle",
      ),
      TaskModel(
        id: _uuid.v4(),
        title: "Sortir les poubelles",
        description: "",
        assignedToId: "Sarah",
        dueDate: DateTime.now().add(const Duration(days: 1)),
        category: "Poubelles",
      ),
      TaskModel(
        id: _uuid.v4(),
        title: "Nettoyer la salle de bain",
        description: "",
        assignedToId: "Marie",
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        category: "Ménage",
        isCompleted: true,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: "Nettoyer la cuisine",
        description: "",
        assignedToId: "Paul",
        dueDate: DateTime.now(),
        category: "Ménage",
      ),
      TaskModel(
        id: _uuid.v4(),
        title: "Arroser les plantes",
        description: "",
        assignedToId: "Tom",
        dueDate: DateTime.now().add(const Duration(days: 2)),
        category: "Ménage",
      ),
      TaskModel(
        id: _uuid.v4(),
        title: "Aspirer le salon",
        description: "",
        assignedToId: "Sarah",
        dueDate: DateTime.now(),
        category: "Ménage",
        isCompleted: true,
      ),
    ];
  }
}
