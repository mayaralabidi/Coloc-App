import 'dart:async';

import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TasksProvider with ChangeNotifier {
  final TaskService _taskService = TaskService();
  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  StreamSubscription<List<TaskModel>>? _tasksSubscription;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;

  Future<void> loadTasks(String colocId) async {
    if (colocId.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    _tasksSubscription?.cancel();
    _tasks = await _taskService.fetchTasks(colocId);
    _tasksSubscription = _taskService.getTasksStream(colocId).listen((tasks) {
      _tasks = tasks;
      notifyListeners();
    });

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createTask(TaskModel task) async {
    if (task.colocId.isEmpty) {
      throw ArgumentError('colocId is required to create a task.');
    }

    _isLoading = true;
    notifyListeners();

    await _taskService.createTask(task);

    _isLoading = false;
    notifyListeners();
  }

  void addTask(TaskModel task) {
    _tasks.add(task);
    notifyListeners();
  }

  void toggleTaskCompletion(String taskId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index >= 0) {
      final oldTask = _tasks[index];
      _tasks[index] = TaskModel(
        id: oldTask.id,
        title: oldTask.title,
        description: oldTask.description,
        isCompleted: !oldTask.isCompleted,
        assignedToId: oldTask.assignedToId,
        dueDate: oldTask.dueDate,
        category: oldTask.category,
        colocId: oldTask.colocId,
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }
}
