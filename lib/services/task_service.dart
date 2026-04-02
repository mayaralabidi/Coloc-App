import '../models/task_model.dart';

class TaskService {
  Future<List<TaskModel>> fetchTasks() async {
    // Mock fetch
    await Future.delayed(const Duration(seconds: 1));
    return [
      TaskModel(
        id: "t1",
        title: "Nettoyer le salon",
        description: "Passer l'aspirateur et ranger le canapé",
        assignedToId: "u1",
        dueDate: DateTime.now().add(const Duration(days: 2)),
      ),
      TaskModel(
        id: "t2",
        title: "Sortir les poubelles",
        description: "Poubelles jaunes et bleues",
        assignedToId: "u2",
        dueDate: DateTime.now(),
        isCompleted: true,
      ),
    ];
  }
}
