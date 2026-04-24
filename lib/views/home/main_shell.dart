import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../controllers/tasks_controller.dart';
import '../../controllers/expenses_controller.dart';
import '../../controllers/events_controller.dart';
import '../../controllers/messages_controller.dart';
import 'dashboard_screen.dart';
import '../tasks/tasks_screen.dart';
import '../tasks/add_task_screen.dart';
import '../docs/documents_screen.dart';
import '../expenses/add_expense_screen.dart';
import '../calendar/calendar_screen.dart';
import '../calendar/add_event_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final GlobalKey<DocumentsScreenState> _docsKey =
      GlobalKey<DocumentsScreenState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser?.colocId != null) {
        final colocId = auth.currentUser!.colocId!;
        context.read<ColocationProvider>().loadColocation(colocId);
        context.read<TasksProvider>().loadTasks(colocId);
        context.read<ExpensesProvider>().init(colocId);
        context.read<EventsProvider>().init(colocId);
        context.read<MessagesProvider>().init(
          colocId,
          currentUserId: auth.currentUser!.id,
          currentUserName: auth.currentUser!.name,
        );
      }
    });
  }

  late final List<Widget> _screens = [
    const DashboardScreen(),
    const TasksScreen(),
    const CalendarScreen(),
    DocumentsScreen(key: _docsKey),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_currentIndex == 3) {
            // Documents tab - trigger pick and upload from the child state
            _docsKey.currentState?.pickAndUploadFile();
          } else if (_currentIndex == 1) {
            // Tasks tab
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()),
            );
          } else if (_currentIndex == 0) {
            // Dashboard -> Quick Add Expense
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
            );
          } else if (_currentIndex == 2) {
            // Agenda tab -> open add event form
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEventScreen()),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Action non configurée pour cet onglet'),
              ),
            );
          }
        },
        backgroundColor: const Color(0xFFF97316), // Orange
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        elevation: 20,
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Accueil'),
              _buildNavItem(1, Icons.check_circle_outline, 'Tâches'),
              const SizedBox(width: 48), // Space for FAB
              _buildNavItem(2, Icons.calendar_today_outlined, 'Agenda'),
              _buildNavItem(3, Icons.description_outlined, 'Docs'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? const Color(0xFF8B5CF6)
        : Colors.grey.shade400; // Purple

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
