import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/tasks_controller.dart';
import '../../models/task_model.dart';
import 'package:intl/intl.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _isUpdating = false;

  Future<void> _toggleCompletion() async {
    final auth = context.read<AuthProvider>();
    final currentName = auth.currentUser?.name;
    if (currentName == null || currentName != widget.task.assignedToId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous ne pouvez pas modifier cette tâche.'),
        ),
      );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final updatedTask = TaskModel(
        id: widget.task.id,
        title: widget.task.title,
        description: widget.task.description,
        isCompleted: !widget.task.isCompleted,
        assignedToId: widget.task.assignedToId,
        dueDate: widget.task.dueDate,
        category: widget.task.category,
        colocId: widget.task.colocId,
        createdByName: widget.task.createdByName,
        createdAt: widget.task.createdAt,
      );

      await context.read<TasksProvider>().updateTask(updatedTask);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour : $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Supprimer la tâche ?'),
        content: const Text(
          'Cette action est irréversible. La tâche sera définitivement supprimée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isUpdating = true);
      try {
        await context.read<TasksProvider>().deleteTask(
          widget.task.colocId,
          widget.task.id,
        );
        if (mounted) Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression : $e')),
        );
      } finally {
        if (mounted) setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignedTo = widget.task.assignedToId;
    final currentUser = context.watch<AuthProvider>().currentUser;
    final isMine = currentUser?.name == assignedTo;
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final dueDate = DateFormat('dd/MM/yyyy').format(widget.task.dueDate);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF8B5CF6),
        title: const Text('Détails de la tâche'),
        actions: [
          if (isAdmin)
            IconButton(
              onPressed: _isUpdating ? null : _deleteTask,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      backgroundColor: const Color(0xFFF4F7FB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: widget.task.isCompleted
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFEEF2FF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.task.isCompleted
                              ? Icons.check
                              : Icons.task_alt,
                          color: widget.task.isCompleted
                              ? const Color(0xFF16A34A)
                              : const Color(0xFF4338CA),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          widget.task.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildLabelValue(
                    'Statut',
                    widget.task.isCompleted ? 'Terminé' : 'À faire',
                  ),
                  const SizedBox(height: 16),
                  _buildLabelValue('Assigné à', assignedTo),
                  const SizedBox(height: 16),
                  _buildLabelValue('Date d\'échéance', dueDate),
                  const SizedBox(height: 16),
                  _buildLabelValue('Catégorie', widget.task.category),
                  const SizedBox(height: 16),
                  _buildLabelValue('Emis par', widget.task.createdByName),
                  const SizedBox(height: 16),
                  _buildLabelValue(
                    'Créé le',
                    DateFormat(
                      'dd/MM/yyyy HH:mm',
                    ).format(widget.task.createdAt),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.task.description.isEmpty
                        ? 'Aucune description.'
                        : widget.task.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Delete button for admins
            if (isAdmin)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _isUpdating ? null : _deleteTask,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    label: const Text(
                      'Supprimer la tâche',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            if (isMine)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isUpdating ? null : _toggleCompletion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.task.isCompleted
                        ? const Color(0xFF6B7280)
                        : const Color(0xFF8B5CF6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isUpdating
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.task.isCompleted
                              ? 'Tâche terminée'
                              : 'Marquer comme terminé',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Cette tâche est assignée à $assignedTo. Seul·e cette personne peut la marquer comme terminée.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabelValue(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label :',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
          ),
        ),
      ],
    );
  }
}
