import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../controllers/tasks_controller.dart';
import '../../models/task_model.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String? _selectedCategory;
  final List<String> _categories = [
    'Vaisselle',
    'Poubelles',
    'Ménage',
    'Autres',
  ];
  String? _selectedAssignee;
  DateTime? _selectedDate;
  bool _isCreating = false;

  final Map<String, String> _userEmojis = {
    'Sarah': '👩',
    'Tom': '👨',
    'Marie': '👱‍♀️',
    'Paul': '👨‍🦲',
  };

  final Map<String, Color> _userColors = {
    'Sarah': const Color(0xFF8B5CF6),
    'Tom': const Color(0xFFF97316),
    'Marie': const Color(0xFF14B8A6),
    'Paul': const Color(0xFF6366F1),
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submitTask() async {
    if (_titleController.text.isEmpty ||
        _selectedCategory == null ||
        _selectedAssignee == null ||
        _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs obligatoires'),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final colocId = auth.currentUser?.colocId;
    if (colocId == null || colocId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de créer la tâche : coloc introuvable.'),
        ),
      );
      return;
    }

    final newTask = TaskModel(
      id: const Uuid().v4(),
      title: _titleController.text,
      description: _descController.text,
      category: _selectedCategory!,
      assignedToId: _selectedAssignee!,
      dueDate: _selectedDate!,
      colocId: colocId,
      createdByName: auth.currentUser?.name ?? 'Utilisateur',
      createdAt: DateTime.now(),
    );

    setState(() {
      _isCreating = true;
    });

    try {
      await context.read<TasksProvider>().createTask(newTask);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la création de la tâche : $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF8B5CF6),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final coloc = context.watch<ColocationProvider>();
    final auth = context.watch<AuthProvider>();
    final currentUserName = auth.currentUser?.name ?? 'Moi';
    final assignees = coloc.members.isNotEmpty
        ? coloc.members.map((member) => member.name).toList()
        : [currentUserName];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(
              0xFF7C3AED,
            ), // Solid purple instead of gradient to match screenshot
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        /*
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 18,
                        ),
                        */
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Nouvelle tâche',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 34), // Balance spacing
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre Input
            _buildTextField(controller: _titleController, hintText: 'Titre'),
            const SizedBox(height: 24),

            // Description Input
            _buildTextField(
              controller: _descController,
              hintText: 'Description',
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            // Catégorie Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Catégorie',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8B5CF6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sélectionner une catégorie',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  value: _selectedCategory,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                  items: _categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(
                        cat,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => _selectedCategory = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Assigné à
            const Text(
              'Assigné à',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B5CF6),
              ),
            ),
            const SizedBox(height: 16),
            if (assignees.isEmpty)
              const Text(
                'Aucun membre trouvé pour cette coloc.',
                style: TextStyle(color: Colors.grey),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: assignees
                      .map(
                        (user) => Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _buildAssigneeBubble(user),
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 32),

            // Date Picker Box
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFF8B5CF6),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Color(0xFF8B5CF6),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Date d\'échéance',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8B5CF6),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedDate == null
                              ? 'jj/mm/aaaa'
                              : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                          style: TextStyle(
                            fontSize: 16,
                            color: _selectedDate == null
                                ? Colors.grey
                                : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFDBA74), // Light orange
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: _isCreating ? null : _submitTask,
                child: _isCreating
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Créer la tâche',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontWeight: FontWeight.bold,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Color _assigneeColor(String name) {
    if (_userColors.containsKey(name)) return _userColors[name]!;
    final palette = [
      const Color(0xFF8B5CF6),
      const Color(0xFFF97316),
      const Color(0xFF14B8A6),
      const Color(0xFF6366F1),
      const Color(0xFFEC4899),
      const Color(0xFF22C55E),
    ];
    final hash = name.codeUnits.fold(0, (sum, code) => sum + code);
    return palette[hash % palette.length];
  }

  String _assigneeEmoji(String name) {
    return _userEmojis[name] ?? (name.isNotEmpty ? name[0].toUpperCase() : '?');
  }

  Widget _buildAssigneeBubble(String name) {
    bool isSelected = _selectedAssignee == name;
    return GestureDetector(
      onTap: () => setState(() => _selectedAssignee = name),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF8B5CF6)
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: _assigneeColor(name),
              child: Text(
                _assigneeEmoji(name),
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}
