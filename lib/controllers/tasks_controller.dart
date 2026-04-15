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

    try {
      _tasksSubscription?.cancel();
      _tasks = await _taskService.fetchTasks(colocId);
      _tasksSubscription = _taskService.getTasksStream(colocId).listen((tasks) {
        _tasks = tasks;
        notifyListeners();
      }, onError: (error) {
        debugPrint('Error in tasks stream: $error');
      });
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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

  Future<void> updateTask(TaskModel task) async {
    if (task.colocId.isEmpty) {
      throw ArgumentError('colocId is required to update a task.');
    }

    _isLoading = true;
    notifyListeners();

    await _taskService.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteTask(String colocId, String taskId) async {
    _isLoading = true;
    notifyListeners();

    await _taskService.deleteTask(colocId, taskId);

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
      final updatedTask = oldTask.copyWith(isCompleted: !oldTask.isCompleted);

      // Optimistic update
      _tasks[index] = updatedTask;
      notifyListeners();

      // Persist to server
      updateTask(updatedTask);
    }
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }
}
