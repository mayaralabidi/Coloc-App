import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../controllers/tasks_controller.dart';
import '../settings/settings_screen.dart';
import '../expenses/expenses_screen.dart';
import '../../controllers/expenses_controller.dart';
import '../../controllers/events_controller.dart';
import '../messages/messages_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final coloc = context.watch<ColocationProvider>();
    final tasksProvider = context.watch<TasksProvider>();
    final expensesProvider = context.watch<ExpensesProvider>();
    final eventsProvider = context.watch<EventsProvider>();
    final user = auth.currentUser;

    final firstName = (user?.name ?? 'Utilisateur').split(' ').first;
    final memberCount = coloc.members.isNotEmpty
        ? coloc.members.length
        : coloc.currentColoc?.memberIds.length ?? 0;
    final tasks = tasksProvider.tasks;
    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final today = DateTime.now();
    final todayTasks = tasks.where((t) {
      final due = t.dueDate;
      return due.year == today.year &&
          due.month == today.month &&
          due.day == today.day;
    }).toList();

    // Calculate total spent by user this month (real data)
    final totalSpentThisMonth = expensesProvider.expenses
        .where(
          (e) =>
              e.date.month == today.month &&
              e.date.year == today.year &&
              e.category != 'Repayment',
        )
        .fold(0.0, (sum, e) => sum + e.amount);

    final todayEventsCount = eventsProvider.todayEvents.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB), // Light bluish-grey background
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header and Overlapping Card ──
            SizedBox(
              height: 310,
              child: Stack(
                children: [
                  // Curved Purple Background
                  ClipPath(
                    clipper: _HeaderClipper(),
                    child: Container(
                      height: 250,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: const EdgeInsets.only(
                        top: 64,
                        left: 24,
                        right: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SettingsScreen(),
                                    ),
                                  );
                                },
                                child: CircleAvatar(
                                  backgroundColor: Colors.white.withOpacity(
                                    0.2,
                                  ),
                                  radius: 24,
                                  child: const Text(
                                    '👩',
                                    style: TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                              Stack(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    radius: 24,
                                    child: const Icon(
                                      Icons.notifications_none,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF97316),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Text(
                                        '3',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Bonjour $firstName 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // "Ma colocation" Card
                  Positioned(
                    top: 180,
                    left: 24,
                    right: 24,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Ma colocation',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.people_outline,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$memberCount',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: Stack(
                              children: coloc.members.asMap().entries.map((
                                entry,
                              ) {
                                final idx = entry.key;
                                final member = entry.value;
                                return _buildAvatar(
                                  idx,
                                  _getMemberColor(member.name),
                                  _getMemberEmoji(member.name),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Statistics Cards ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard(
                    Icons.check_circle_outline,
                    const Color(0xFF8B5CF6),
                    '$totalTasks',
                    'Tâches',
                    valueColor: const Color(0xFFF97316),
                  ),
                  _buildStatCard(
                    Icons.attach_money,
                    const Color(0xFF8B5CF6),
                    '${totalSpentThisMonth.toStringAsFixed(0)} DT',
                    'Dépenses',
                    valueColor: const Color(0xFFF97316),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ExpensesScreen()),
                    ),
                  ),
                  _buildStatCard(
                    Icons.calendar_today_outlined,
                    const Color(0xFF8B5CF6),
                    '$todayEventsCount',
                    "Agenda",
                    valueColor: const Color(0xFFF97316),
                  ),
                  _buildStatCard(
                    Icons.chat_bubble_outline,
                    const Color(0xFF8B5CF6),
                    '$memberCount',
                    'Messages',
                    valueColor: const Color(0xFFF97316),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MessagesScreen()),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── To Do List ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'À faire aujourd\'hui',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (todayTasks.isEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Aucune tâche prévue pour aujourd\'hui.',
                        style: TextStyle(
                          color: Color(0xFF475569),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ] else
                    ...todayTasks
                        .take(3)
                        .expand(
                          (task) => [
                            _buildTaskItem(
                              task.title,
                              'Assigné à ${task.assignedToId}',
                              task.isCompleted,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                  const SizedBox(
                    height: 50,
                  ), // Padding to keep clear of FAB/NavBar
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(int index, Color color, String emoji) {
    return Positioned(
      left: index * 28.0,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(
          radius: 20,
          backgroundColor: color,
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
      ),
    );
  }

  Color _getMemberColor(String name) {
    final colors = [
      const Color(0xFF8B5CF6),
      const Color(0xFFF97316),
      const Color(0xFF14B8A6),
      const Color(0xFF6366F1),
      const Color(0xFFEC4899),
    ];
    final hash = name.codeUnits.fold(0, (sum, code) => sum + code);
    return colors[hash % colors.length];
  }

  String _getMemberEmoji(String name) {
    const emojis = ['👩', '👨', '👱‍♀️', '👨‍🦲', '👱‍♂️'];
    final hash = name.codeUnits.fold(0, (sum, code) => sum + code);
    return emojis[hash % emojis.length];
  }

  Widget _buildStatCard(
    IconData icon,
    Color iconColor,
    String value,
    String label, {
    Color? valueColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: valueColor ?? const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(String title, String subtitle, bool isCompleted) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isCompleted
                    ? const Color(0xFF14B8A6)
                    : Colors.grey.shade300,
                width: 2,
              ),
              color: isCompleted ? const Color(0xFF14B8A6) : Colors.transparent,
            ),
            child: isCompleted
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isCompleted ? Colors.grey : const Color(0xFF1E293B),
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 30);
    // Control point below height to create a smooth outward curve
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 20,
      size.width,
      size.height - 30,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
