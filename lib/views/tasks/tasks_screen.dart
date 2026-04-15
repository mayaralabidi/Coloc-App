import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/tasks_controller.dart';
import '../../models/task_model.dart';
import '../../controllers/colocation_controller.dart';
import 'package:intl/intl.dart';
import 'task_detail_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _selectedCategory = 'Toutes';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final colocId = context.read<AuthProvider>().colocId;
      if (colocId != null && colocId.isNotEmpty) {
        context.read<TasksProvider>().loadTasks(colocId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasksProvider = context.watch<TasksProvider>();
    final coloc = context.watch<ColocationProvider>();

    final tasks = tasksProvider.tasks.where((t) {
      if (_selectedCategory == 'Toutes') return true;
      return t.category == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(130),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ), // Actually, design doesn't show curve at bottom of header here, but let's keep it flush or slight round
          ),
          child: Column(
            children: [
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        // Switch tab back to Accueil
                        // Rather than popping, maybe just jump if it's within the shell space...
                        // But since it's a tab, let's assume we can notify up or just do nothing if deeply nested.
                        Navigator.maybePop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Tâches ménagères',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterPill('Toutes'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Vaisselle'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Poubelles'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Ménage'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: tasksProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tasks.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Aucune tâche trouvée pour cette colocation. Ajoutez une nouvelle tâche en appuyant sur +.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: tasks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return _buildTaskCard(task, coloc);
              },
            ),
    );
  }

  Widget _buildFilterPill(String title) {
    bool isSelected = _selectedCategory == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF97316) : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF8B5CF6),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task, ColocationProvider coloc) {
    // Determine visuals based on category
    Color catColor;
    IconData icon;
    if (task.category == 'Vaisselle') {
      catColor = const Color(0xFF3B82F6); // Blue
      icon = Icons.restaurant;
    } else if (task.category == 'Poubelles') {
      catColor = const Color(0xFF10B981); // Green
      icon = Icons.delete_outline;
    } else if (task.category == 'Ménage') {
      catColor = const Color(0xFF8B5CF6); // Purple
      icon = Icons.cleaning_services; // Or sparkles
    } else {
      catColor = const Color(0xFFF59E0B); // Amber
      icon = Icons.water_drop_outlined;
    }

    String timeLabel = _formatDueDate(task.dueDate);

    // Mock avatar assignment mapping
    String emoji = '👨‍🦲';
    Color avatarBg = const Color(0xFFF97316);
    if (task.assignedToId == 'Sarah') {
      emoji = '👩';
      avatarBg = const Color(0xFF8B5CF6);
    } else if (task.assignedToId == 'Marie') {
      emoji = '👱‍♀️';
      avatarBg = const Color(0xFF14B8A6);
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            // Left border
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: catColor, width: 4)),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: catColor),
                ),
                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$timeLabel • ${task.assignedToId}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                // Right Column (Avatar + Status)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: avatarBg,
                      child: Text(emoji, style: const TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: task.isCompleted
                            ? const Color(0xFF14B8A6).withOpacity(
                                0.2,
                              ) // Mint green bg
                            : const Color(
                                0xFFF97316,
                              ).withOpacity(0.15), // Orange bg
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        task.isCompleted ? 'Terminé' : 'À faire',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: task.isCompleted
                              ? const Color(0xFF0F766E)
                              : const Color(0xFFC2410C),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final difference = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;

    if (difference == 0) return "Aujourd'hui";
    if (difference == 1) return "Demain";
    if (difference == -1) return "Hier";
    if (difference > 1) return "Dans $difference jours";
    return DateFormat('dd/MM').format(date);
  }
}
